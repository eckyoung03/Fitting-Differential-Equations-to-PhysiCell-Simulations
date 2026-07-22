using PhysiCellModelManager

# if you launch the script from the project directory, you don't need this next line explicitly calling initializeModelManager
initializeModelManager("/home/hpc/younge4/install_physicell/PCMM_Model4") 

############ set up ############

custom_code = ic_cell = rulesets_collection = config = "model_4"

inputs = InputFolders(
    config,
    custom_code;
    ic_cell = ic_cell,
    rulesets_collection = rulesets_collection
)
############ make the simulations short ############

# We will set the default simulations to have a lower max time.
# This will serve as a reference for the following simulations.
xml_path = ["overall"; "max_time"]
value = 7500
dv_max_time = DiscreteVariation(xml_path, value)
reference = createTrial(inputs, dv_max_time; n_replicates=0) # since we don't want to run this, set the n_replicates to 0

############ set up variables to control running simulations ############

# you can force the recompilation, but it is usually only necesary if you change core code
# if you change custom code, it is recommended you make a new custom codes folder in PCMM_Model1/data/inputs/custom_codes...
# ...especially if the database already has simulations run with that custom code
force_recompile = false

# PhysiCellModelManager.jl records which simulations all use the same parameter vector...
# ...to reuse them (unless the user opts out)
use_previous = false # if true, will attempt to reuse simulations with the same parameters; otherwise run new simulations

# a monad refers to a single collection of identical simulations...
# except for randomness (could be do to the initial seed or stochasticity introduced by omp threading)
# n_replicates is the number of replicates to run for each parameter vector...
# ...PhysiCellModelManager.jl records which simulations all use the same parameter vector...
# ...and will attempt to reuse these (unless the user opts out)...
# ...so this parameter is the _min_ because there may already be many sims with the same parameters
n_replicates = 1

############ set up parameter variations ############

# assume you have the template project with "default" as a cell type...
# ...let's vary their cycle durations and apoptosis rates

# get the xml path to duration of phase 0 of the default cell type
# this is a list of strings in which each string is either...
# 	1) the name of a tag in the xml file OR
# 	2) the name of a tag along with the value of one attribute (name:attribute_name:attribute_value)


xml_path = [
    "cell_definitions",
    "cell_definition:name:cancer",
    "phenotype",
    "cell_transformations",
    "transformation_rates",
    "transformation_rate:name:invasive cancer"
]
base_val = 0.01
vals = collect(range(base_val/3, stop=3*base_val, length=10))
dv_transformation = DiscreteVariation(xml_path, vals)

rule_path = rulePath("invasive cancer", "transform to cancer", "increasing_signals", "max_response")
base_val2 = 0.1
vals2 = collect(range(base_val2/3, stop=3*base_val2, length=10))
dv_saturation = DiscreteVariation(rule_path, vals2)

rule_path3 = rulePath("cancer", "cycle entry", "increasing_signals", "max_response")
base_val3 = 3*0.00093
dv_saturation_oxy = DiscreteVariation(rule_path3, base_val3)

rule_path4 = rulePath("cancer", "cycle entry", "increasing_signals", "signal:name:oxygen", "half_max")
base_val4 = 21.5/4
dv_half_oxy = DiscreteVariation(rule_path4, base_val4)

# now combine them into a list:
discrete_variations = [dv_transformation, dv_saturation, dv_saturation_oxy, dv_half_oxy]

############ run the sampling ############

# now create the sampling (varied parameter values) with these parameters
# we will give it a reference to the monad with the short max time
sampling = createTrial(reference, discrete_variations; n_replicates=n_replicates, use_previous=use_previous)

# at this point, we have only added the sampling to the database...
# ...along with the monads and simulations that make it up
# before running, we will set the number of parallel simulations to run.
# note: this will only be used when running locally, i.e., not on an HPC
# by default, PhysiCellModelManager.jl will run the simulations serially, i.e., 1 in "parallel".
# change this by calling:
setNumberOfParallelSims(4) # for example, to run 4 simulations in parallel

# you can change this default behavior on your machine by setting an environment variable...
# called PCMM_NUM_PARALLEL_SIMS
# this is read during `initializeModelManager`...
# meaning subsequent calls to `setNumberOfParallelSims` will overwrite the value
# A simple way to use this when running the script is to run in your shell:
# `PCMM_NUM_PARALLEL_SIMS=4 julia PCMM_Model1/scripts/GenerateData.jl`

# now run the sampling
out = run(sampling; force_recompile=force_recompile)

# If you are running on an SLURM-based HPC, PhysiCellModelManager.jl will detect this and calls to `sbatch`...
# ...to parallelize the simulations, batching out each simulation to its own job.


