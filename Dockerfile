# Dockerfile for reproducible Flutter/Android builds
FROM ghcr.io/cirruslabs/flutter:stable

USER root

# Configuración para evitar errores de permisos con Git y dependencias necesarias
RUN git config --global --add safe.directory '*' && \
    apt-get update && \
    apt-get install -y openjdk-17-jdk wget unzip && \
    rm -rf /var/lib/apt/lists/*

ENV ANDROID_SDK_ROOT=/opt/android-sdk
ENV PATH="$PATH:/opt/android-sdk/cmdline-tools/latest/bin:/opt/android-sdk/platform-tools:/opt/android-sdk/emulator"

RUN mkdir -p $ANDROID_SDK_ROOT/cmdline-tools && \
    cd $ANDROID_SDK_ROOT/cmdline-tools && \
    wget -q https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip -O cmdline-tools.zip && \
    unzip -q cmdline-tools.zip && \
    mv cmdline-tools latest && \
    rm cmdline-tools.zip && \
    yes | sdkmanager --licenses && \
    sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"

WORKDIR /app
COPY . .

# 1. Bajar dependencias
RUN flutter pub get

# 2. IMPORTANTE: Generar el código (Freezed, JSON Serializable, etc.)
# Esto crea los archivos .g.dart y .freezed.dart necesarios para compilar
RUN dart run build_runner build --delete-conflicting-outputs

ENTRYPOINT ["bash", "./build_apk.sh"]