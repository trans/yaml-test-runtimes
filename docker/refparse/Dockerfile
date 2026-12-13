ARG FROM
FROM $FROM
ARG REPO
ARG TAG

WORKDIR /build

COPY bin/* /export/usr/local/bin/

RUN git init --quiet \
 && git remote add origin $REPO \
 && git fetch origin $TAG \
 && git reset --hard FETCH_HEAD \
 && true

RUN git fetch origin node_modules \
 && git worktree add --detach node_modules FETCH_HEAD \
 && rm -r node_modules/.git node_modules/yaml \
 && mv node_modules /export/ \
 && true

RUN cp \
        parser-1.2/javascript/bin/yaml-parser \
        /export/usr/local/bin/yaml-reference-parser.js \
 && cp \
        parser-1.2/javascript/lib/* \
        /export/usr/local/lib/ \
 && true
