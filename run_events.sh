#!/bin/bash

#SBATCH --partition=gpu            # <-- Add this line
#SBATCH --nodelist=mb-mil101   
#SBATCH --exclusive
#SBATCH --gres=gpu:1           # Request one GPU
#SBATCH --job-name=RemRun_p1
#SBATCH --output=logs/RemRun_p1_%j.out
#SBATCH --cpus-per-task=4
#SBATCH --mem-per-cpu=1G


module load releases/2022a
module load Python/3.10.4-GCCcore-11.3.0
module load CUDA/12.1.1

echo "Starting full script at $(date +"%Y-%m-%d_%H-%M-%S")"

# Define backends
backends="fortran cppavx2"
# processes=('g g > t t~' 'g g > t t~ g' 'g g > t t~ g g' 'u u~ > e+ e-' 'u u~ > e+ e- g' 'u u~ > e+ e- g g')
processes=('g g > t t~ g g')
n_events=300000
sleep_time=200

nvidia-smi
cat /proc/cpuinfo

nvidia-smi \
  --query-gpu=timestamp,power.draw,utilization.gpu\
  --format=csv,nounits \
  --loop-ms=500 > rem_gpulog_p1.txt &
GPUPID=$!

p=1

for process in "${processes[@]}"; do

    process_name=$(echo "$process" | xargs python -c "import sys; print(''.join(sys.argv[1:]).replace('>','_').replace('~','x').replace(' ','_'))") 
    for backend in $backends; do
        echo "=== Running for backend: $backend and process: $process_name ==="       
        cd /home/ucl/cp3/rrichi/MG5_aMC_v3_6_3/work_dr/gridpack_${backend}_${process_name}/
        tar xzf run_01_gridpack.tar.gz
        # for p in 4 2 1; do
        echo "Sleeping for $sleep_time s before running $backend with p: $p, for process: $process_name"
        sleep $sleep_time
        echo "Starting running with p: $p, for process: $process_name  with $backend at $(date +"%Y-%m-%d_%H-%M-%S")" 
        ./run.sh 300000 24
        # if [[ $backend == "fortran" ]]; then
        #     if [[ $p -eq 1 && $process_name == "gg_ttxgg" ]]; then
        #         ./run.sh 300000 24
        #     else
        #         :   ##do nothing (skip)
        #     fi
        # else
        #     if [[ $p -eq 1 ]]; then
        #         ./run.sh $n_events 24
        #     else
        #         ./run.sh -p $p $n_events 24
        #     fi
        # fi


          
          echo "Ending running with p: $p, for process: $process_name with $backend at $(date +"%Y-%m-%d_%H-%M-%S")" 
        # done
    done

    cd ..
done

kill $GPUPID
 

echo "Ending Full script at $(date +"%Y-%m-%d_%H-%M-%S")"
