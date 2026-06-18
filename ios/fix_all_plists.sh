#!/bin/bash
echo "=== Adding MinimumOSVersion to all plists ==="

# Fonction pour ajouter/set MinimumOSVersion
add_min_version() {
    local plist="$1"
    if [ -f "$plist" ]; then
        # Vérifie si la clé existe
        if ! /usr/libexec/PlistBuddy -c "Print :MinimumOSVersion" "$plist" 2>/dev/null; then
            echo "ADDING MinimumOSVersion to $plist"
            /usr/libexec/PlistBuddy -c "Add :MinimumOSVersion string 13.0" "$plist"
        else
            # Met à jour si existe déjà
            current=$(/usr/libexec/PlistBuddy -c "Print :MinimumOSVersion" "$plist")
            if [[ "$current" < "8.0" ]]; then
                echo "UPDATING $plist from $current to 13.0"
                /usr/libexec/PlistBuddy -c "Set :MinimumOSVersion 13.0" "$plist"
            fi
        fi
    fi
}

# 1. Pour tous les pods
echo "--- Fixing Pods ---"
find Pods -name "Info.plist" -type f | while read plist; do
    add_min_version "$plist"
done

# 2. Pour les frameworks Flutter
echo "--- Fixing Flutter frameworks ---"
add_min_version "Flutter/App.framework/Info.plist"
add_min_version "Flutter/Flutter.framework/Info.plist"

# 3. Pour Runner.app
echo "--- Fixing Runner ---"
add_min_version "Runner/Info.plist"

# 4. Pour les générés
echo "--- Fixing generated files ---"
find build -name "Info.plist" -type f 2>/dev/null | while read plist; do
    add_min_version "$plist"
done

echo "=== Done ==="