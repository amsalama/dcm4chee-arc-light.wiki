## Overview

One may choose to send Procedure Status Update HL7 Order OMG^O19 message to external systems on receive of studies. This 
can be applicable when there is no possibility of archive receiving a MWL or MPPS referencing the studies.  

## Configuration

- Configure a [[HL7 Receiver]]
- By default, the archive is pre-configured with a `*` HL7 Application, which implies that it can accept HL7 messages 
from any system, even those which are not capable of sending the correct Application and Facility name in MSH segment. 
When the archive acts as a sender of HL7 messages, it is recommended to clone this HL7 application. Hence, go to 
`Menu -> Configuration -> Devices -> dcm4chee-arc -> Device Extension -> Child Objects -> HL7 Application -> * -> 
Clone this HL7 application`. Specify a suitable name and `Save`. 
- Next, to configure other settings to activate this feature, go back to `Device Extension -> Archive Device Extension`.
- Set `HL7 Procedure Status Update Task Polling Interval`, `HL7 Procedure Status Update Delay` and 
`HL7 Procedure Status Update PID PV1`. 
- Select the above configured [[HL7 Receiver]] as `HL7 Procedure Status Update Receiving Application` and  
the cloned HL7 application on the device extension level as `HL7 Procedure Status Update Sending Application` and `Save`.

## Test and Verification

- Start [hl7rcv tool](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-hl7rcv/README.md) which 
simulates an external system capable of receiving HL7 messages.

    ````
    hl7rcv -b 2576
    ````

- Send studies to archive using [storescu tool](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md) 
which simulates modalities sending studies to archive.

    ````
    storescu -c DCM4CHEE@localhost:11112 /path-to-studies
    ````
  
- Once the configured `HL7 Procedure Status Update Task Polling Interval` and `HL7 Procedure Status Update Delay` values 
are reached, verify in the `hl7rcv` tool window, that the `OMG^O19` messages are received for the studies stored to the 
archive. Alternatively, these messages are also stored on the filesystem path where you started the tool.

- Optionally, one may also go to `Monitoring` page `Queues` tab and select `HL7 Forward Tasks` and verify the `HL7Send` 
tasks as `COMPLETED`