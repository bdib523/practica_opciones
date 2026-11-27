#!/bin/bash

uso() {
    echo "Uso: $0 -x|-a|-c|-v archivo.tar"
    echo "  -x archivo.tar   Extraer el TAR en el directorio actual"
    echo "  -a archivo.tar   Añadir al TAR todos los .txt encontrados en el sistema"
    echo "  -c archivo.tar   Crear un TAR con el contenido de HOME"
    echo "  -v archivo.tar   Mostrar el contenido del TAR"
}

operacion=""
archivo=""

# Primero se procesan las opciones; la operación se ejecuta después
while getopts ":x:a:c:v:" opcion; do
    case "$opcion" in
        x|a|c|v)
            if [ -n "$operacion" ]; then
                echo "Error: solo se puede indicar una operación (-x, -a, -c o -v)."
                uso; exit 1
            fi
            operacion="$opcion"
            archivo="$OPTARG"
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

# Comprobación de argumentos
if [ -z "$operacion" ]; then
    echo "Error: debes indicar una operación y un archivo .tar."
    uso; exit 1
fi

# Ejecutar la operación
case "$operacion" in
    x)
        if [ ! -f "$archivo" ]; then
            echo "Error: el archivo '$archivo' no existe."; exit 1
        fi
        tar -xf "$archivo" && echo "Extraído en el directorio actual: $(pwd)"
        ;;
    c)
        # -C entra en HOME para guardar rutas relativas
        tar -cf "$archivo" -C "$HOME" . && echo "Creado $archivo con el contenido de: $HOME"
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
        # Excluir sistemas de archivos virtuales; solo archivos regulares; errores descartados
        find / \
            \( -path /proc -o -path /sys -o -path /dev -o -path /run \) -prune -o \
            -type f -name "*.txt" -print0 2>/dev/null |
            xargs -0 -r tar -rf "$archivo" 2>/dev/null
        echo "Archivos .txt del sistema añadidos a $archivo"
        ;;
esac
