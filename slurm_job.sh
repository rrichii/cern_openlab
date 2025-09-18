#!/bin/bash
#this file uses producing_gridpack.sh to produce gridpack for different backends in different nodes, it takes a single process and multiple backends

set -e

module load releases/2022a
module load Python/3.10.4-GCCcore-11.3.0
module load CUDA/12.1.1


processes=('g g > t t~' 'g g > t t~ g' 'g g > t t~ g g' 'u u~ > e+ e-' 'u u~ > e+ e- g' 'u u~ > e+ e- g g')

mkdir -p logs

for process in "${processes[@]}"; do
    process_name=$(echo "$process" | xargs python -c "import sys; print(''.join(sys.argv[1:]).replace('>','_').replace('~','x').replace(' ','_'))")
    for backend in $backends; do
        echo "Submitting job for process: ${process_name} backend: $backend"
        if [ $backend == "cuda" ]; then
        sbatch --partition=gpu --exclusive --gres=gpu:1 --job-name=${process_name}_${backend} --output=logs/${process_name}_${backend}_%j.out producing_gridpack.sh $backend $process
        else
        sbatch --partition=gpu --job-name=${process_name}_${backend} --output=logs/${process_name}_${backend}_%j.out producing_gridpack.sh $backend $process
        fi
    done
done

