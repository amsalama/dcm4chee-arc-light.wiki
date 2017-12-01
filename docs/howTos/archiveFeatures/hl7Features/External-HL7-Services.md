## Overview

This feature enables sending HL7 ADT messages to an external HL7 application using Archive UI. Current supported ADT 
messages are : 
- ADT^A28 - Create Patient 
- ADT^A31 - Update Patient
- ADT^A40 - Change Patient ID
- ADT^A47 - Merge Patient

Note that the external HL7 application should be part of a device having at least one Application Entity because currently patient data is accessible only by DICOM query. Standalone devices which just contain HL7 application is not currently supported.

## Configuration

Add a [Remote Application Entity](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities) and
an external [HL7 Receiver](https://github.com/dcm4che/dcm4chee-arc-light/wiki/HL7-Receiver) if not configured already.
Ensure that the Remote Application Entity and HL7 Receiver are added as part of the same device. 

### Using Archive UI

1. Go to `Menu->Configuration`, then on `Devices` page, `Edit` the device that was created while configuring [Remote Application Entity](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities). 
Go to `Child objects` and select the required Application Entity from the dropdown of `Network AEs`.
2. Next go to `Extensions` and `Edit extension` of `Network AE Extension`. Select HL7 Application that was created while 
configuring [HL7 Receiver](https://github.com/dcm4che/dcm4chee-arc-light/wiki/HL7-Receiver) for the field `HL7 Application name` and `Save`.

Note : One also needs to add/update [Vendor Data](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Vendor-Data) to use this feature.

## Testing

1. Go back to Studies page and select mode `External AET`. From the AET dropdown select the Remote Application Entity 
that was configured.
2. One may query for `Patient` and choose to update patient information, change patient ID or merge patient. Alternatively 
one may `Create Patient` by selecting it from `More Functions` dropdown.
