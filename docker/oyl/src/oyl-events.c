/* Print the yaml-test-suite events Oyl's parser produces for a YAML
 * stream read from a file or stdin. On a parse error, the events before
 * it are printed, then the error goes to stderr and the exit status is 1. */

#include <oyl/oyl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static char *slurp(FILE *in, size_t *len) {
    size_t cap = 65536, n = 0;
    char *buf = malloc(cap);
    if (!buf) return NULL;
    for (;;) {
        n += fread(buf + n, 1, cap - n, in);
        if (n < cap) break;
        char *grown = realloc(buf, cap * 2);
        if (!grown) { free(buf); return NULL; }
        buf = grown;
        cap *= 2;
    }
    if (ferror(in)) { free(buf); return NULL; }
    *len = n;
    return buf;
}

static void put_str(oyl_str s) {
    fwrite(s.data, 1, s.len, stdout);
}

static void put_escaped(oyl_str s) {
    for (size_t i = 0; i < s.len; i++) {
        char c = s.data[i];
        switch (c) {
        case '\\': fputs("\\\\", stdout); break;
        case '\0': fputs("\\0", stdout); break;
        case '\b': fputs("\\b", stdout); break;
        case '\n': fputs("\\n", stdout); break;
        case '\r': fputs("\\r", stdout); break;
        case '\t': fputs("\\t", stdout); break;
        default: putchar(c); break;
        }
    }
}

static void put_props(const oyl_event *e) {
    if (e->anchor.len) { fputs(" &", stdout); put_str(e->anchor); }
    if (e->tag.len) { fputs(" <", stdout); put_str(e->tag); putchar('>'); }
}

static void put_event(const oyl_event *e) {
    switch (e->type) {
    case OYL_EVT_STREAM_START: puts("+STR"); break;
    case OYL_EVT_STREAM_END:   puts("-STR"); break;
    case OYL_EVT_DOC_START:    puts(e->implicit ? "+DOC" : "+DOC ---"); break;
    case OYL_EVT_DOC_END:      puts(e->implicit ? "-DOC" : "-DOC ..."); break;
    case OYL_EVT_MAPPING_START:
        fputs(e->flow ? "+MAP {}" : "+MAP", stdout);
        put_props(e);
        putchar('\n');
        break;
    case OYL_EVT_MAPPING_END:  puts("-MAP"); break;
    case OYL_EVT_SEQUENCE_START:
        fputs(e->flow ? "+SEQ []" : "+SEQ", stdout);
        put_props(e);
        putchar('\n');
        break;
    case OYL_EVT_SEQUENCE_END: puts("-SEQ"); break;
    case OYL_EVT_SCALAR:
        fputs("=VAL", stdout);
        put_props(e);
        switch (e->scalar_style) {
        case OYL_SCALAR_PLAIN:         fputs(" :", stdout); break;
        case OYL_SCALAR_SINGLE_QUOTED: fputs(" '", stdout); break;
        case OYL_SCALAR_DOUBLE_QUOTED: fputs(" \"", stdout); break;
        case OYL_SCALAR_LITERAL:       fputs(" |", stdout); break;
        case OYL_SCALAR_FOLDED:        fputs(" >", stdout); break;
        }
        put_escaped(e->value);
        putchar('\n');
        break;
    case OYL_EVT_ALIAS:
        fputs("=ALI *", stdout);
        put_str(e->value);
        putchar('\n');
        break;
    case OYL_EVT_NONE: break;
    }
}

int main(int argc, char **argv) {
    FILE *in = stdin;
    if (argc > 2 || (argc == 2 && argv[1][0] == '-' && argv[1][1])) {
        fprintf(stderr, "Usage: oyl-events [<input-file>]\n");
        return 2;
    }
    if (argc == 2 && strcmp(argv[1], "-") != 0) {
        in = fopen(argv[1], "rb");
        if (!in) { perror(argv[1]); return 2; }
    }

    size_t len = 0;
    char *input = slurp(in, &len);
    if (in != stdin) fclose(in);
    if (!input) { fprintf(stderr, "oyl-events: could not read input\n"); return 2; }

    oyl_arena *arena = oyl_arena_new(65536);
    oyl_parser *parser = arena ? oyl_parser_new(input, len, arena) : NULL;
    if (!parser) { fprintf(stderr, "oyl-events: out of memory\n"); return 2; }

    int status = 0;
    for (;;) {
        const oyl_event *e;
        oyl_status st = oyl_parse_next(parser, &e);
        if (st != OYL_OK) {
            oyl_mark m = oyl_parser_error_mark(parser);
            const char *msg = oyl_parser_error(parser);
            fflush(stdout);
            fprintf(stderr, "Parse error at line %zu, column %zu: %s\n",
                    m.line, m.col, msg ? msg : oyl_status_str(st));
            status = 1;
            break;
        }
        put_event(e);
        if (e->type == OYL_EVT_STREAM_END || e->type == OYL_EVT_NONE) break;
    }

    oyl_parser_free(parser);
    oyl_arena_free(arena);
    free(input);
    fflush(stdout);
    return status;
}
