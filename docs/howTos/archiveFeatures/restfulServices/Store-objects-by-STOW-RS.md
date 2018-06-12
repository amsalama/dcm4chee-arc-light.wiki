### Overview
One may use the RESTful service supported by the archive to store objects over the web. This can be done in one of the following ways : 

Using Archive UI
----------------

![stowrs.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/stowrs.puml)

1. To upload bulkdata (pdf, image or video), this can be done on study level or on MWL level. One can find this option when clicked against 
the study/MWL on the 3 vertical dots. An upward arrow indicating `Upload file` lets one upload bulkdata to this study or MWl.

2. To upload DICOM objects, go to `More functions` and select `Upload DICOM objects` to select any number of DICOM objects 
that needs to be uploaded. 

Using dcm4che tool
------------------
Simply use the stowrs tool from dcm4che library. See below examples. 

1. Send stow request to stowRS Receiver with the attribute given and img.jpeg bulkData.
````
stowrs -m PatientName=John^Doe -u http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies img.jpeg
````

2. Send stow request to stowRS Receiver with the attribute given and img.jpeg bulkData.
````
stowrs -t json --xc -m PatientID=P1 -u http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies img1.jpeg img2.jpg img3.jpeg
````

3. Send stow request to stowRS Receiver with the given dicom file.
````
stowrs -u http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies
object1.dcm object2.dcm
````

Note : 
- Multiple DICOM files can be sent at a time in one request to the archive. 
- With -t option specified as json, multiple bulkdata files (of same file type, i.e. for eg. only images or only pdfs 
or only videos) can be sent at a time in one request to the archive. 
- Supported bulkdata extensions are `pdf, jpg, jpeg, mpg, mpg2` and `mpeg`. 

See `stowrs --help` for more information.

Using curl
----------

According [DICOM Part 18, 6.6. STOW-RS](ftp://medical.nema.org/medical/dicom/current/output/html/part18.html#sect_6.6.1.1.1) 
wrap the DICOM Part 10 files into a [MIME Multipart/Related](https://tools.ietf.org/html/rfc2387) message, before sending it 
by a HTTP POST request, e.g. on Linux:
```bash
echo -ne "\r\n--myboundary\r\nContent-Type: application/dicom\r\n\r\n" > mime.head
echo -ne "\r\n--myboundary--" > mime.tail
cat mime.head dicom-file1.dcm mime.head dicom-file2.dcm mime.tail > study.dcm
curl -X POST -H "Content-Type: multipart/related; type=\"application/dicom\"; boundary=myboundary" \
     http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies --data-binary @study.dcm
```

Alternatively one may directly store - [testStudy.dcm](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/data/testStudy.dcm). 
This DICOM object consists of metadata of 2 images and corresponding pixel data of both the images. Store this to the archive using below command : 

````
curl -X POST -H "Content-Type: multipart/related; type=\"application/dicom+json\"; boundary=myboundary" \ 
http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies --data-binary @testStudy.dcm

````

Corresponding JPEG data can be verified - [Anonymized1 image](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/data/Anonymized1.jpg)
and [Anonymized2 image](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/data/Anonymized2.jpg)