## Overview

This feature enables Primary Archive to work on an External/Remote Archive (also a dcm4chee-archive) for the following :
- Reject Study/Series/Instance
- Export Study/Series/Instance
- Retrieve Multiple Studies
- Upload Bulkdata on Specific study


## Configuration

- Configure a [Remote Application Entity](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities)
acting as destination(s) for the `Export` feature or the `Retrieve Multiple Studies` feature.
- Also add a [DICOM Exporter](https://github.com/dcm4che/dcm4chee-arc-light/wiki/DICOM-Exporter).
- Add [Remote Application Entity](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities) for the 
Remote Archive.

## Testing

- On archive UI, select `External AET` from top left dropdown and then select the AE of remote archive. 
- For External/Remote Archive, queries are available only on `Patient` or `Study` level from top right query selector dropdown.
- Select the Study/Series/Instance to `reject` or `export` on this remote archive.
- One may also use `Upload Bulkdata` on Specific study.
- From `M̀ore Functions` dropdown, one may `Retrieve Multiple Studies` which actually does C-Move of objects (selected based on the applied filters) to specific destination.