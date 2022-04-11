## Overview 

On receive of first object of a Series, _**only**_ one of the following 4 code flows (see left to right) is executed :  

- [[Protect Individual Studies from getting Expired]]
- Freeze Series of an already FROZEN Study
- [[Freeze Expiration Date Individual Studies]]
- Expire Studies and/or Individual Series 

![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/uml/study-retention-policy.svg)

## Configuration

Configure one or more [[Study Retention Policy]] based on one's requirements.

## Testing

### Required dcm4che Tools

- [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md)
  simulating the external object source (e.g. modality) STORESCU, from which objects are being received.

### Verification

- Store a study to archive whose objects have slice thickness as 0.75 (as shown above in configuration)

          storescu -c <AET>@<host>:<port>  /<path_to_study>

- Using the archive UI, see the `Study Expiration Date` set in the private attributes as shown below :

![study_retention_policy.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/study_retention_policy.png)

- Similarly verify also on Series level. 