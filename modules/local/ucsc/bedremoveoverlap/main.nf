process UCSC_BEDREMOVEOVERLAP {
    tag "$meta.id"
    label 'process_single'

    conda "${moduleDir}/environment.yml"
    container "${ workflow.containerEngine in ['singularity', 'apptainer'] && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/ucsc-bedremoveoverlap:482--h0b57e2e_0' :
        'quay.io/biocontainers/ucsc-bedremoveoverlap:482--h0b57e2e_0' }"

    input:
    tuple val(meta), path(bed), val(suffix)

    output:
    tuple val(meta), path("*.${suffix}"), emit: removed
    tuple val("${task.process}"), val('ucsc'), val('482'), topic: versions, emit: versions_ucsc
    // WARN: Version information not provided by tool on CLI. Please update this string when bumping container versions.
    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    """
    bedRemoveOverlap \\
        $args \\
        $bed \\
        ${prefix}.${suffix}
    """

    stub:
    def prefix = task.ext.prefix ?: "${meta.id}"
    """
    touch ${prefix}.${suffix}
    """
}
