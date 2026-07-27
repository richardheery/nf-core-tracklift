process UCSC_FETCHCHROMSIZES {
    tag "$assembly"
    label 'process_single'

    conda "${moduleDir}/environment.yml"
    container "${ workflow.containerEngine in ['singularity', 'apptainer'] && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/ucsc-fetchchromsizes:482--h0b57e2e_0' :
        'quay.io/biocontainers/ucsc-fetchchromsizes:482--h0b57e2e_0' }"

    input:
    val assembly

    output:
    path "${assembly}.chrom.sizes", emit: sizes
    tuple val("${task.process}"), val("ucsc"), val("<version>"), topic: versions, emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    """
    fetchChromSizes \\
    	$args \\
    	$assembly > \\
    	${assembly}.chrom.sizes
    
    if ! awk 'NF != 2 || \$2 !~ /^[0-9]+$/ {exit 1}' ${assembly}.chrom.sizes; then
    	echo "ERROR: '${assembly}' not found or invalid chromosome sizes file generated" >&2
    	exit 1
    fi
    """

    stub:
    """
    touch ${assembly}.chrom.sizes
    """
}
