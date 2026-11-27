#!/bin/bash

uso() {
    echo "Uso:"
    echo "./procesos.sh usuario [tty]"
}

# Apartado 1: comprobar argumentos
if [ $# -lt 1 ] || [ $# -gt 2 ]; then
    echo "Error: debes indicar un usuario."
    echo
    uso
    exit 1
fi

usuario="$1"
tty_filtro="$2"

if ! id "$usuario" &>/dev/null; then
    echo "Error: el usuario '$usuario' no existe en el sistema."
    exit 1
fi

log="procesos_${usuario}.log"

# Apartado 2 y 3: obtener procesos y guardarlos (PID y nombre)
if [ -z "$tty_filtro" ]; then
    ps -u "$usuario" -o pid=,comm= > "$log"
else
    ps -u "$usuario" -o pid=,comm=,tty= | awk -v t="$tty_filtro" '$3 == t {print $1, $2}' > "$log"
fi

echo "Registro generado: $log"

if [ ! -s "$log" ]; then
    echo "No hay procesos que mostrar para esos criterios."
    exit 0
fi

echo
echo "Procesos encontrados:"
cat "$log"
echo

# Apartado 4: preguntar uno a uno
while read -r pid nombre; do
    # Comprobar que el PID sigue existiendo y pertenece al usuario
    propietario=$(ps -o user= -p "$pid" 2>/dev/null | tr -d ' ')
    if [ "$propietario" != "$usuario" ]; then
        echo "El proceso $pid ($nombre) ya no existe o no pertenece a $usuario. Se omite."
        continue
    fi

    read -r -p "¿Deseas finalizar el proceso $pid ($nombre)? (s/n): " respuesta </dev/tty
    case "$respuesta" in
        s|S)
            if kill "$pid" 2>/dev/null; then
                echo "Señal SIGTERM enviada al proceso $pid."
            else
                echo "No se pudo finalizar el proceso $pid (¿permisos?)."
            fi
            ;;
        *)
            echo "Proceso $pid no finalizado."
            ;;
    esac
done < "$log"
