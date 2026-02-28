#!/bin/bash
# Empaqueta el proyecto mxmaster3juan en un .tar.gz portable
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_NAME="mxmaster3juan"
DATE=$(date +%Y%m%d)
ARCHIVE="${PROJECT_NAME}-${DATE}.tar.gz"

echo "Empaquetando $PROJECT_NAME..."

tar czf "$SCRIPT_DIR/$ARCHIVE" \
    -C "$SCRIPT_DIR/.." \
    --exclude='.git' \
    --exclude='*.tar.gz' \
    "$PROJECT_NAME"

echo "Paquete creado: $SCRIPT_DIR/$ARCHIVE"
echo "Tamano: $(du -h "$SCRIPT_DIR/$ARCHIVE" | cut -f1)"
echo ""
echo "Para instalar en otro equipo:"
echo "  tar xzf $ARCHIVE"
echo "  cd $PROJECT_NAME"
echo "  ./install.sh"
