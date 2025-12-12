# 1. CAMBIO CRÍTICO: Usamos el registro oficial nuevo.
# 'stable' debería traer la versión más reciente de Flutter (compatible con tu Dart 3.9.2)
FROM ghcr.io/cirruslabs/flutter:stable

# 2. Necesario para instalar paquetes y configurar Android en /opt
USER root

# 3. Prevenir errores de GIT en CI/CD (dubious ownership) e instalar dependencias.
# Esto es vital cuando copias archivos desde el host al contenedor
# Nota: Flutter 3.35+ podría preferir Java 21, pero Java 17 suele funcionar bien todavía.
RUN apt-get update && \
    apt-get install -y openjdk-17-jdk wget unzip git && \
    git config --global --add safe.directory '*' && \
    rm -rf /var/lib/apt/lists/*

# 5. Variables de entorno (optimizadas en un solo bloque)
ENV ANDROID_SDK_ROOT=/opt/android-sdk \
    PATH="$PATH:/opt/android-sdk/cmdline-tools/latest/bin:/opt/android-sdk/platform-tools:/opt/android-sdk/emulator"

# 6. Instalación de herramientas de Android
# Usamos el zip 11076708 que ya tenías, es correcto para versiones recientes.
RUN mkdir -p $ANDROID_SDK_ROOT/cmdline-tools && \
    cd $ANDROID_SDK_ROOT/cmdline-tools && \
    wget -q https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip -O cmdline-tools.zip && \
    unzip -q cmdline-tools.zip && \
    mv cmdline-tools latest && \
    rm cmdline-tools.zip && \
    yes | sdkmanager --licenses && \
    # Instalamos la API 34. Si tu app requiere API 35 (Android 15), cambia el 34 por 35 aquí
    sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"

WORKDIR /app
COPY . .

# 7. Descargar dependencias
RUN flutter pub get

ENTRYPOINT ["bash", "./build_apk.sh"]