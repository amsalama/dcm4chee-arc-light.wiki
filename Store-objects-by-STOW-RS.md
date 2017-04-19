According [DICOM Part 18, 6.6. STOW-RS](ftp://medical.nema.org/medical/dicom/current/output/html/part18.html#sect_6.6.1.1.1) you have to wrap the DICOM Part 10 files into a [MIME Multipart/Related](https://tools.ietf.org/html/rfc2387) message, before sending it by a HTTP POST request, e.g. on Linux:
```bash
echo -ne "\r\n--myboundary\r\nContent-Type: application/dicom\r\n\r\n" > mime.head
echo -ne "\r\n--myboundary--" > mime.tail
cat mime.head dicom-file1.dcm mime.head dicom-file2.dcm mime.tail > testStudy.dcm
curl -X POST -H "Content-Type: multipart/related; type=application/dicom; boundary=myboundary" \
     http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies --data-binary @testStudy.dcm
```

Alternatively one may directly store - [testStudy.dcm](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/data/testStudy.dcm). This DICOM object consists of metadata and JPEG pixel data. Store this to the archive using below command : 

````
curl -X POST -H "Content-Type: multipart/related; type=application/dicom+json; boundary=myboundary" http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies --data-binary @testStudy.dcm

````

Corresponding JPEG data can be verified - [JPEG](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/data/wado.jpg)