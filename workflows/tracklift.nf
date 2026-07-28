/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    IMPORT MODULES / SUBWORKFLOWS / FUNCTIONS
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/
include { softwareVersionsToYAML } from '../subworkflows/nf-core/utils_nfcore_pipeline'
include { GNU_SORT  } from '../modules/nf-core/gnu/sort'
include { TABIX_BGZIP  } from '../modules/nf-core/tabix/bgzip'
include { UCSC_BEDGRAPHTOBIGWIG  } from '../modules/nf-core/ucsc/bedgraphtobigwig'
include { UCSC_LIFTOVER  } from '../modules/nf-core/ucsc/liftover'
include { UCSC_BEDREMOVEOVERLAP  } from '../modules/local/ucsc/bedremoveoverlap'
include { UCSC_BIGWIGTOBEDGRAPH  } from '../modules/local/ucsc/bigwigtobedgraph'

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    RUN MAIN WORKFLOW
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

workflow TRACKLIFT {

    take:
    ch_samplesheet // channel: samplesheet read in from --input
    chain_ch = Channel.fromPath(params.chain)
    sizes_ch = Channel.fromPath(params.sizes)
    
    main:
    
    UCSC_BIGWIGTOBEDGRAPH(ch_samplesheet)
    UCSC_LIFTOVER(UCSC_BIGWIGTOBEDGRAPH.out.bedgraph, chain_ch)
    GNU_SORT(UCSC_LIFTOVER.out.lifted.map({meta, bed -> tuple(meta, bed, "sorted.bedGraph")}))
    UCSC_BEDREMOVEOVERLAP(GNU_SORT.out.sorted.map({meta, bed -> tuple(meta, bed, "overlaps_removed.bedGraph")}))
    UCSC_BEDGRAPHTOBIGWIG(UCSC_BEDREMOVEOVERLAP.out.removed, sizes_ch)
    
    emit:
    bigwig = UCSC_BEDGRAPHTOBIGWIG.out.bigwig
    
}

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    THE END
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/
