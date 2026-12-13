ARG FROM
FROM $FROM
ARG REPO
ARG TAG

RUN apk add cargo

WORKDIR /yaml-serde

RUN git init --quiet \
 && git remote add origin $REPO \
 && git fetch origin $TAG \
 && git reset --hard FETCH_HEAD \
 && true

# The event parser is private to yaml_serde. Add the bridge inside the crate.
COPY bridge/test_suite_events.rs /yaml-serde/src/test_suite_events.rs
RUN printf '\nmod test_suite_events;\npub use test_suite_events::write_test_suite_events;\n' \
        >> /yaml-serde/src/lib.rs

WORKDIR /yaml-rust-test

COPY Cargo.* ./
COPY src ./src

RUN cargo build --locked

RUN mkdir -p /export/usr/local/bin \
 && cp target/debug/yaml-rust-test \
        /export/usr/local/bin/yaml-test-parse-rustyaml
