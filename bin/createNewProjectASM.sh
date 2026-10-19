SCRIPT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"

if [ -z "$1" ]; then
    # Falls kein Argument übergeben wurde, den Benutzer zur Eingabe auffordern
    read -p "Bitte geben Sie einen Projektnamen ein: " project_name
else
    # Projektname aus dem Argument übernehmen
    project_name=$1
fi

"$SCRIPT_DIR/createGenericProject.sh" --asm "$project_name"