## Overview

For cases wherein responses for WADO RS metadata and QIDO may be too large, this can be compressed using Undertow 
settings in Wildfly. This enables the client to accept responses compressed and deflate it later on their systems.

## Configuration

- Set filter settings in archive's Wildfly using JBoss CLI in a new console window :

        > $WILDFLY_HOME/bin/jboss-cli.sh -c [UNIX]
        > %WILDFLY_HOME%\bin\jboss-cli.bat -c [Windows]
        [standalone@localhost:9990 /] /subsystem=undertow/configuration=filter/gzip=gzipFilter/:add
        [standalone@localhost:9990 /] /subsystem=undertow/server=default-server/host=default-host/filter-ref=gzipFilter/:add(predicate="regex(pattern='[metadata|instances|series|studies]$',value=%R) and regex(pattern='GET',value=%m)")
        
## Test

- Invoke QIDO [Search for Studies](https://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/QIDO-RS/SearchForStudies) 
service requesting response to be compressed in gzip format using [curl](https://curl.haxx.se/)

    ````
    curl -H "Accept-Encoding: gzip" -X GET 'http[s]://<archive-host>:<port>/dcm4chee-arc/aets/<AET>/rs/studies' > <fileName>.gz 
    ```` 
- Invoke WADO [Retrieve Study Metadata](https://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/WADO-RS/RetrieveStudyMetadata) 
service requesting response to be compressed in gzip format using [curl](https://curl.haxx.se/)

    ````
    curl -H "Accept-Encoding: gzip" -X GET 'http[s]://<archive-host>:<port>/dcm4chee-arc/aets/<AET>/rs/studies/<StudyIUID>/metadata' > <fileName>.gz 
    ```` 
- Unzip the compressed file to view the JSON response

    ````
    gzip -d <fileName>.gz
    ````