## Overview

One may choose to freeze study/series by which further updates to expiration date of these studies/series can be avoided. 

- [[Study Retention Policy triggered on C-Store]]
- [[Apply Retention Policy]]
- [[HL7 Triggered Expire Studies]]
- Using [Update Study Expiration Date](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/IOCM-RS/UpdateStudyExpirationDate) 
and also setting the query parameter `FreezeExpirationDate=true`.

Note : 
- The only way to `Unfreeze (=Update)` Expiration Date of Study/Series is by using [Update Study Expiration Date](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/IOCM-RS/UpdateStudyExpirationDate) 
and also setting the query parameter `FreezeExpirationDate=false`.
- `Unfreeze (=Update)` Expiration Date of Series of `FROZEN` Study is _**not**_ allowed using [Update Series Expiration Date](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/IOCM-RS/UpdateSeriesExpirationDate)

## Configuration

Configure one or more [[Study Retention Policy]] or [[HL7 Study Retention Policy]] based on one's requirements.

In order to be able to freeze the expiration date of studies/series, set the `Freeze Expiration Date` to `True`.

## Verification

- Based on any of the triggers used as mentioned in [[Expire Studies]], apply expiration date to studies/series and 
freeze it.
- Using the archive UI, see the `Study Expiration Date` and `Study Expiration State` as `FROZEN` set in the private 
attributes as shown below :

![freeze-expiration-date.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/freeze-expiration-date.png)

- Similarly verify also on Series level. 