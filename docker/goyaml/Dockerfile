ARG FROM
FROM $FROM
ARG REPO
ARG TAG

WORKDIR /yaml

RUN git init --quiet \
 && git remote add origin $REPO \
 && git fetch origin $TAG \
 && git reset --hard FETCH_HEAD \
 && true

COPY src/cmd/go-yaml-test /yaml/cmd/go-yaml-test

RUN mkdir -p /export/usr/local/bin \
 && go build -o /export/usr/local/bin/yaml-test-parse-goyaml ./cmd/go-yaml-test
