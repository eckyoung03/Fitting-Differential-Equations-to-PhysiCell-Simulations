#!/bin/bash
        
#BATCH --chdir=./                     # Set the working directory
#SBATCH --mail-user=younge4@tcnj.edu      # Who to send emails to
#SBATCH --mail-type=ALL                  # Send emails on start, end and failure
#SBATCH --job-name=model_4_param_sweep       # Name to show in the job queue
#SBATCH --ntasks-per-node=1                       # Total number of mpi tasks requested
#SBATCH --nodes=10                        # Total number of nodes requested
#SBATCH --partition=long                 # Partition (a.k.a. queue) to use
#SBATCH --time=10-00:00:00                # Max run time (days-hh:mm:ss) ... adjust as necessary

module add julia/1.11.7

# Run serial program
echo "Starting on "`date`
julia scripts/GenerateData.jl
echo "Finished on "`date`