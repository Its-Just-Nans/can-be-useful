#!/bin/bash

rm -rf dist/
mkdir -p dist/


mapfile -t projects < .github/projects.txt


output_folders=("dist" "public")

# Loop through each element in the array
for project in "${projects[@]}"; do
    echo "building $project"
    date +"%Y-%m-%dT%H:%M:%S%z"
    if [ ! -d "$project" ]; then
        echo "No project folder '$project'"
        continue
    fi
    pushd "$project" || exit 1
    if [ -e "build.sh" ]; then
        time ./build.sh
    elif [ -f "package.json" ]; then
        time npm install --force
        time npm run build
    else
        # copy all
        mkdir -p dist/
        cp -R * dist/
    fi
    for output_folder in "${output_folders[@]}"; do
        if [ -e "$output_folder" ]; then
            echo "Copying from '$project/$output_folder' to dist/$project"
            rm -rf "../dist/$project"
            cp -R "$output_folder/" "../dist/$project"
            break
        else
            echo "No output folder '$project/$output_folder' in $project"
        fi
    done
    popd || exit 1
done

python -m pip install -U indexage
cd dist/ || exit 1
python -m indexage . --skip-exists --link https://github.com/Its-Just-Nans/can-be-useful/tree/main/ || exit 1
cd ..|| exit 1
