Use [Apply Retention Policy](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/IOCM-RS/applyRetentionPolicy) 
RESTful service to expire studies/series.

[[/uml/apply-retention-policy.svg]]

## Configuration

Configure one or more [[Study Retention Policy]] based on one's requirements.

## Testing

- Use curl to invoke the [Apply Retention Policy](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/IOCM-RS/applyRetentionPolicy) 
RESTful service.
- Using the archive UI, see the `Study Expiration Date` set in the private attributes as shown below :

![study_retention_policy.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/study_retention_policy.png)

- Similarly verify also on Series level. 