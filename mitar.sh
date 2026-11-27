#!/bin/bash

uso() {
    echo "Uso: $0 -x|-a|-c|-v archivo.tar [-D directorio]"
    echo "  -x archivo.tar   Extraer el TAR"
    echo "  -a archivo.tar   Añadir los .txt encontrados al TAR"
    echo "  -c archivo.tar   Crear un TAR con el contenido de un directorio (HOME por defecto)"
    echo "  -v archivo.tar   Mostrar el contenido del TAR"
    echo "  -D directorio    Directorio de trabajo (opcional, no válido con -v)"
}

operacion=""
archivo=""
directorio=""

# Primero se procesan TODAS las opciones; la operación se ejecuta después
while getopts ":x:a:c:v:D:" opcion; do
    case "$opcion" in
        x|a|c|v)
            if [ -n "$operacion" ]; then
                echo "Error: solo se puede indicar una operación (-x, -a, -c o -v)."
                uso; exit 1
            fi
            operacion="$opcion"
            archivo="$OPTARG"
            ;;
        D)
            directorio="$OPTARG"
            ;;
        :)
            echo "Error: la opción -$OPTARG necesita un argumento."
            uso; exit 1
            ;;
        \?)
            echo "Error: opción no reconocida: -$OPTARG"
            uso; exit 1
            ;;
    esac
done

# Comprobaciones
if [ -z "$operacion" ]; then
    echo "Error: debes indicar una operación y un archivo .tar."
    uso; exit 1
fi

if [ "$operacion" = "v" ] && [ -n "$directorio" ]; then
    echo "Error: no se puede utilizar -D junto con -v."
    uso; exit 1
fi

if [ -n "$directorio" ]; then
    if [ ! -d "$directorio" ] || [ ! -r "$directorio" ] || [ ! -x "$directorio" ]; then
        echo "Error: el directorio '$directorio' no existe o no es accesible."
        exit 1
    fi
    # Ruta absoluta (para no perderla si luego cambiamos de directorio)
    directorio="$(cd "$directorio" && pwd)"
fi

# Ejecutar la operación
case "$operacion" in
    x)
        if [ ! -f "$archivo" ]; then
            echo "Error: el archivo '$archivo' no existe."; exit 1
        fi
        destino="${directorio:-.}"
        tar -xf "$archivo" -C "$destino" && echo "Extraído en: $destino"
        ;;
    c)
        origen="${directorio:-$HOME}"
        # -C entra en el directorio para guardar rutas relativas
        tar -cf "$archivo" -C "$origen" . && echo "Creado $archivo con el contenido de: $origen"
        ;;
    v)
        if [ ! -f "$archivo" ]; then
            echo "Error: el archivo '$archivo' no existe."; exit 1
        fi
        tar -tf "$archivo"
        ;;
    a)
        if [ ! -f "$archivo" ]; then
            echo "Error: el archivo '$archivo' no existe."; exit 1
        fi
        busqueda="${directorio:-/}"
        # Excluir sistemas de archivos virtuales; solo archivos regulares; errores descartados
        find "$busqueda" \
            \( -path /proc -o -path /sys -o -path /dev -o -path /run \) -prune -o \
            -type f -name "*.txt" -print0 2>/dev/null |
            xargs -0 -r tar -rf "$archivo" 2>/dev/null
        echo "Archivos .txt de '$busqueda' añadidos a $archivo"
        ;;
esac
