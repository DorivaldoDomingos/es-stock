#!/bin/sh
# Junta os scripts da pasta scripts_txt (00 a 12) no create.sql
cd "$(dirname "$0")" && cat scripts_txt/*.txt > create.sql && echo "create.sql gerado"
