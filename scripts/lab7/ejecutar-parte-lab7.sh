#!/usr/bin/env bash
# Ejecutar desde la raíz del repositorio preparado para el laboratorio 7.
set -euo pipefail
case "${1:-}" in
  B) casos=(C01) ;;
  C) casos=(C03 C04) ;;
  D) casos=(C07 C08) ;;
  E) casos=(C12 C13 C14) ;;
  F) casos=(C17 C18) ;;
  *) echo "Uso: bash ejecutar-parte-lab7.sh B|C|D|E|F"; exit 2 ;;
esac
[[ -f scripts/t6/caso.sh && -f config/.env ]] || { echo "Faltan el kit T6 o config/.env en esta carpeta."; exit 2; }
alumno=$( . config/.env; printf '%s' "${ESTUDIANTE:-}")
[[ $alumno =~ ^E[0-9]{3}$ ]] || { echo "Define tu código asignado en config/.env."; exit 2; }
compgen -G 'backups/*_lab7-inicio/SHA256SUMS' >/dev/null || { echo "Prepara y verifica la copia lab7-inicio antes de medir."; exit 2; }
for caso in "${casos[@]}"; do
  for fase in provocar entender diagnosticar solucionar validar observar; do
    bash scripts/t6/caso.sh "$caso" "$fase"
    carpeta=docs/bitacora/lab7/evidencia/casos
    archivo=$(find "$carpeta" -maxdepth 1 -name "*_${caso}_${fase}.txt" | sort | tail -1)
    [[ -s $archivo ]] && grep -Fq "alumno=$alumno " "$archivo" || { echo "Falta la evidencia para $caso $fase."; exit 3; }
    if [[ $fase == validar ]]; then
      grep -aq '^OK' "$archivo" && ! grep -aq '^FALLO' "$archivo" || { echo "Revisa la validación de $caso."; exit 3; }
    fi
  done
done