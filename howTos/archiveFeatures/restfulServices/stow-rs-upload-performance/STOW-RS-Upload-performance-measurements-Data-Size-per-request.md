### Overview

Enable to send huge datasets of DICOM data to STOW-RS server by splitting them into several http requests sent over one 
TCP connection.

Upload performance measurements have been done for total data size sent to server starting from 100MB upto 10GB with(-out)
using different limits for different types of modality objects.

- Limits used for the tests

| Limit | Description |
| --- | --- |
| - | No Limit specified : Send all data in one HTTP multipart request |
| 250MB | Limit each HTTP multipart request in one TCP connection to 250MB | 
| 500MB | Limit each HTTP multipart request in one TCP connection to 500MB |
| 750MB | Limit each HTTP multipart request in one TCP connection to 750MB |
| 1GB | Limit each HTTP multipart request in one TCP connection to 1GB |

- Modality objects data used in tests

| Modality Type | Size per object |
| --- | --- |
| MR | 513.3KB |
| CT | 1.9MB |
| CR | 5.9MB |
| DX | 11MB |

Note : Limit can be specified only as number of files, therefore to limit HTTP request based on data size, one has to use
the corresponding number of files equalling that data size.
Eg. For 250MB limit, following number of files should be used as value for `--limit` 
- MR : 476 files 
- CT : 125 files
- CR : 40 files
- DX : 22 files

### Data size upload performance measurements

Start [stowrsd](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-stowrsd/README.md) tool acting
  as STOW-RS server

````
stowrsd -b 8080 --ignore
````

1) No Limit specified

Invoke STOW RS service as
````
stowrs --url http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies /path-to-DICOM-files
````

![NoLimit-DataSizeVsTime.jpg](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/stowRSUploadPerformance/noOfObjs/NoLimit-DataSizeVsTime.jpg)

2) Limit 250MB

eg. Invoke STOW RS service to store DX files as
````
stowrs --limit 22 --url http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies /path-to-DX-DICOM-files
````

![Limit250MB-DataSizeVsTime.jpg](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/stowRSUploadPerformance/noOfObjs/Limit250MB-DataSizeVsTime.jpg)

3) Limit 500MB

![Limit500MB-DataSizeVsTime.jpg](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/stowRSUploadPerformance/noOfObjs/Limit500MB-DataSizeVsTime.jpg)

4) Limit 750MB

![Limit750MB-DataSizeVsTime.jpg](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/stowRSUploadPerformance/noOfObjs/Limit750MB-DataSizeVsTime.jpg)

5) Limit 1GB

![Limit1GB-DataSizeVsTime.jpg](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/stowRSUploadPerformance/noOfObjs/Limit1GB-DataSizeVsTime.jpg)


### Data size upload performance measurements : Modality wise data

1) MR modality objects : Per object size 513.3 KB

![MR-DataSizeVsTime.jpg](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/stowRSUploadPerformance/noOfObjs/MR-DataSizeVsTime.jpg)

2) CT modality objects : Per object size 1.9 MB

![CT-DataSizeVsTime.jpg](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/stowRSUploadPerformance/noOfObjs/CT-DataSizeVsTime.jpg)

3) CR modality objects : Per object size 5.9 MB

![CR-DataSizeVsTime.jpg](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/stowRSUploadPerformance/noOfObjs/CR-DataSizeVsTime.jpg)

4) DX modality objects : Per object size 11 MB

![DX-DataSizeVsTime.jpg](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/stowRSUploadPerformance/noOfObjs/DX-DataSizeVsTime.jpg)