ARG FROM
FROM $FROM
ARG REPO
ARG TAG

RUN apk add linux-headers

WORKDIR /build

RUN git init --quiet \
 && git remote add origin $REPO \
 && git fetch origin $TAG \
 && git reset --hard FETCH_HEAD \
 && true

# Expose POSIX declarations such as posix_memalign in strict C mode.
RUN ./bootstrap.sh \
 && ./configure CPPFLAGS=-D_POSIX_C_SOURCE=200809L \
 && make install

COPY bin/* /export/usr/local/bin/

RUN cp -P \
        /usr/local/bin/fy-tool \
        /export/usr/local/bin/ \
 && cp -P \
        /usr/local/lib/libfyaml* \
        /export/usr/local/lib/ \
 && true
