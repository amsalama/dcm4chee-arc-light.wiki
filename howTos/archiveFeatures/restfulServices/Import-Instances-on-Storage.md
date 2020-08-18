## Overview

This page explains briefly how one can migrate study objects to Dcm4chee Archive 5.x without having to resend the objects 
to archive. This benefits the user as the objects could be on a storage system of an old archive, and user just has to 
reference this storage in a RESTful service. The invoked RESTful service then starts importing the objects from this 
storage system and creates database records for them.

## Configuration

- Configure the storage system containing the objects, as explained in [[Generic Storage]]

## Test Steps

Assuming the objects present in `path/to/old/storage/directory/2010` folder are to be imported and the [[Generic Storage]] 
which refers this storage directory path `path/to/old/storage/directory` is configured as `migrated-data`, the 
[Import Instances](https://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/IMPORT-RS/ImportInstances)
RESTful service can be invoked as follows :

```
$ cd path/to/old/storage/directory
$ find 2010 -type f | curl -v -H "Content-Type: text/plain" --data-binary @- http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/instances/storage/migrated-data
```