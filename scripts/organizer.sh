#!/bin/zsh

# 1. Directory to organize
DIR="$HOME/Downloads"

# Check if directory exists
if [[ ! -d "$DIR" ]]; then
    echo "Directory $DIR does not exist. Using current directory."
    DIR="."
fi

cd "$DIR"

# 2. Preparation
# mkdir -p creates folders if they don't exist
mkdir -p Images Documents Scripts

echo "Organizing files in $(pwd)..."

# 3. Moving files
# 2>/dev/null hides the "No such file" error if the extension isn't found
mv *.jpg *.png *.jpeg Images/ 2>/dev/null
mv *.pdf *.docx *.txt Documents/ 2>/dev/null
mv *.sh *.py Scripts/ 2>/dev/null

echo "Organization complete."
