#!/bin/bash

module load releases/2022a
module load Python/3.10.4-GCCcore-11.3.0
module load CUDA/12.1.1

backend=$1   
shift
process="$@"   

process_name=$(echo "$process" | xargs python -c "import sys; print(''.join(sys.argv[1:]).replace('>','_').replace('~','x').replace(' ','_'))")

timestamp=$(date +"%Y-%m-%d_%H-%M-%S")
echo "Starting full script at $timestamp"
echo "Using process: $process"
echo "Using backend: $backend"

# Step 1: Generate MadGraph command file
genfile="generate_${process_name}_$backend"

cat > "$genfile" <<EOF
generate $process
EOF

if [ $backend == "cuda" ]; then   
    echo "output madevent_gpu ${process_name}_$backend -nojpeg"  >> $genfile
else
    echo "output madevent_simd ${process_name}_$backend -nojpeg" >> $genfile
fi

echo "launch" >> $genfile
echo "set gridpack True" >> $genfile
echo "set cudacpp_backend $backend" >> $genfile

# Run MadGraph
../bin/mg5_aMC $genfile

mkdir -p gridpack_${backend}_${process_name}
mv ${process_name}_$backend/run_01_gridpack.tar.gz gridpack_${backend}_${process_name}/
echo "Gridpack moved to gridpack_${backend}_${process_name}/"

echo "Ending full script at $timestamp"



