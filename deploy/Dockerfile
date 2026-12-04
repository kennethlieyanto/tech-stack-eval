# syntax=docker/dockerfile:1

# Build the .NET projects once per target. The image targets are:
#   api, blazor-server, blazor-server-vanilla, blazor-auto, blazor-wasm,
#   avalonia-browser, flutter
#
# The deployment workflow passes:
#   APP_BASE_PATH       public path of a static app (e.g. /blazor-wasm/)
#   PUBLIC_API_BASE_URL public API base for browser clients (e.g. https://.../api/)

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS sdk

FROM sdk AS wasm-sdk
# The WebAssembly publish pipeline shells out to Python from emscripten.
RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 \
    && ln -sf /usr/bin/python3 /usr/bin/python \
    && rm -rf /var/lib/apt/lists/* \
    && dotnet workload install wasm-tools

FROM sdk AS build-api
WORKDIR /src
COPY . .
# Publish sequentially. Two parallel stages sharing the same NuGet cache mount
# raced and corrupted the cache on GitHub Actions.
RUN --mount=type=cache,target=/root/.nuget/packages,sharing=locked \
    dotnet publish Demo.Api/Demo.Api.csproj -c Release -o /out/api \
    && dotnet publish Demo.Seeder/Demo.Seeder.csproj -c Release -o /out/seeder

FROM sdk AS build-blazor-server
WORKDIR /src
COPY . .
RUN --mount=type=cache,target=/root/.nuget/packages,sharing=locked \
    dotnet publish BlazorServer/BlazorServer.csproj -c Release -o /out

FROM sdk AS build-blazor-server-vanilla
WORKDIR /src
COPY . .
RUN --mount=type=cache,target=/root/.nuget/packages,sharing=locked \
    dotnet publish blazor-server-vanilla/BlazorServerVanilla.csproj -c Release -o /out

FROM sdk AS build-blazor-auto
ARG PUBLIC_API_BASE_URL=https://mobile-eval.suryapamenang.com/api/
WORKDIR /src
COPY . .
RUN --mount=type=cache,target=/root/.nuget/packages,sharing=locked \
    dotnet publish BlazorAuto/BlazorAuto/BlazorAuto.csproj -c Release -o /out
RUN find /out/wwwroot -name appsettings.json -exec sed -i "s|http://localhost:5231|${PUBLIC_API_BASE_URL}|" {} +

FROM wasm-sdk AS build-blazor-wasm
ARG APP_BASE_PATH=/blazor-wasm/
ARG PUBLIC_API_BASE_URL=https://mobile-eval.suryapamenang.com/api/
WORKDIR /src
COPY . .
RUN --mount=type=cache,target=/root/.nuget/packages,sharing=locked \
    dotnet publish BlazorWasmPWA/BlazorWasmPWA.csproj -c Release -o /out
RUN set -eux; \
    APP_BASE_PATH="${APP_BASE_PATH%/}/"; \
    sed -i -E "s|<base href=\"[^\"]*\" ?/?>|<base href=\"${APP_BASE_PATH}\">|" /out/wwwroot/index.html; \
    sed -i "s|\"start_url\": \"/\"|\"start_url\": \"${APP_BASE_PATH}\"|; s|\"scope\": \"/\"|\"scope\": \"${APP_BASE_PATH}\"|" /out/wwwroot/manifest.webmanifest; \
    find /out/wwwroot -name appsettings.json -exec sed -i "s|http://localhost:5231|${PUBLIC_API_BASE_URL}|" {} +

FROM wasm-sdk AS build-avalonia-browser
ARG APP_BASE_PATH=/avalonia/
WORKDIR /src
COPY . .
RUN --mount=type=cache,target=/root/.nuget/packages,sharing=locked \
    dotnet publish Avalonia/Avalonia.Browser/Avalonia.Browser.csproj -c Release -o /out
RUN set -eux; \
    APP_BASE_PATH="${APP_BASE_PATH%/}/"; \
    sed -i -E "s|<base href=\"[^\"]*\" ?/?>|<base href=\"${APP_BASE_PATH}\">|" /out/wwwroot/index.html

FROM ghcr.io/cirruslabs/flutter:3.41.9 AS build-flutter
ARG PUBLIC_API_BASE_URL=https://mobile-eval.suryapamenang.com/api/
ARG FLUTTER_APP_BASE_PATH=/flutter/
WORKDIR /src
# Warm the pub cache before copying the rest of the app.
COPY flutter/pubspec.yaml flutter/pubspec.lock ./flutter/
RUN cd flutter && flutter pub get
COPY flutter ./flutter
RUN cd flutter && flutter build web --release \
    --base-href "${FLUTTER_APP_BASE_PATH%/}/" \
    --dart-define=API_BASE_URL="${PUBLIC_API_BASE_URL}"

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS api
WORKDIR /app/api
COPY --from=build-api /out/api ./
COPY --from=build-api /out/seeder /app/seeder
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
USER 1654
ENTRYPOINT ["dotnet", "Demo.Api.dll"]

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS blazor-server
WORKDIR /app
COPY --from=build-blazor-server /out ./
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
USER 1654
ENTRYPOINT ["dotnet", "BlazorServer.dll"]

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS blazor-server-vanilla
WORKDIR /app
COPY --from=build-blazor-server-vanilla /out ./
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
USER 1654
ENTRYPOINT ["dotnet", "BlazorServerVanilla.dll"]

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS blazor-auto
WORKDIR /app
COPY --from=build-blazor-auto /out ./
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
USER 1654
ENTRYPOINT ["dotnet", "BlazorAuto.dll"]

FROM nginxinc/nginx-unprivileged:1.27-alpine AS blazor-wasm
COPY deploy/nginx-static.conf /etc/nginx/conf.d/default.conf
COPY --from=build-blazor-wasm /out/wwwroot /usr/share/nginx/html
EXPOSE 8080

FROM nginxinc/nginx-unprivileged:1.27-alpine AS avalonia-browser
COPY deploy/nginx-static.conf /etc/nginx/conf.d/default.conf
COPY --from=build-avalonia-browser /out/wwwroot /usr/share/nginx/html
EXPOSE 8080

FROM nginxinc/nginx-unprivileged:1.27-alpine AS flutter
COPY deploy/nginx-static.conf /etc/nginx/conf.d/default.conf
COPY --from=build-flutter /src/flutter/build/web /usr/share/nginx/html
EXPOSE 8080
