ARG FROM
FROM $FROM
ARG REPO
ARG TAG

WORKDIR /build

RUN git init --quiet \
 && git remote add origin $REPO \
 && git fetch origin $TAG \
 && git reset --hard FETCH_HEAD \
 && true

RUN make static

COPY src/ /src/

RUN cc -O2 -Iinclude /src/oyl-events.c build/liboyl.a \
        -o /export/usr/local/bin/oyl-events \
 && true

COPY bin/* /export/usr/local/bin/
