ARG FROM
FROM $FROM
ARG TAG

ENV DOTNET_NOLOGO=1 \
    DOTNET_CLI_TELEMETRY_OPTOUT=1

COPY src /src

RUN for app in event json; do \
        dotnet publish /src/$app \
            --output /build/$app \
            --configuration Release \
            --runtime linux-musl-x64 \
            --self-contained true \
            -p:IncludeNativeLibrariesForSelfExtract=true \
            -p:YamlDotNetVersion="${TAG#v}" \
            || exit 1; \
    done

RUN mkdir -p /export/usr/local/bin \
 && cp /build/event/dotnet-yamldotnet-event \
        /export/usr/local/bin/yaml-test-parse-dotnet
