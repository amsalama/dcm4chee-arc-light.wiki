## Overview

- By protecting studies/series one ensures that any further updates to expiration date of these studies/series, by any of 
the triggers mentioned in [[Expire Studies]], will be not allowed. The studies/series are permanently `FROZEN`. 
- Protecting studies/series which already have an expiration date set to them, ensures that these will not be picked by 
[[Reject Expired Studies]].

Note : The only way to `Unfreeze` the studies/series is by using [Update Study Expiration Date](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/IOCM-RS/UpdateStudyExpirationDate) 
and also setting the query parameter `FreezeExpirationDate=false`.

## Configuration

Configure one or more [[Study Retention Policy]] or [[HL7 Study Retention Policy]] based on one's requirements.

In order to be able to freeze the expiration date of studies/series, set the `Freeze Expiration Date` to `True` and 
`Revoke Expiration Date` to `True`.

## Verification

- Based on any of the triggers used as mentioned in [[Expire Studies]], protect studies/series.
- Using the archive UI, see `Study Expiration State` as `FROZEN` set in the private attributes. Notice that 
there is no value for `Study Expiration Date`, this means that it is null (or `= Not Set`). This ensures that now the 
study is `FROZEN` permanently. 

![protect-studies.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/protect-studies.png)

- Similarly verify also on Series level. 