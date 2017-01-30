Basic DcmStorageID attributes are described here: http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/storage.html#dcmstorageid

To configure S3 backend, use:

    dcmURI: jclouds:s3:<endpoint>
    dcmProperty: identity=<access-key>
    dcmProperty: credential=<secret-key>
    dcmProperty: container=<bucket-name>
    dcmProperty: containerExists=<true|false> (optional, default: false)
    dcmProperty: jclouds.trust-all-certs=<true|false> (optional, tested: true)
    dcmProperty: jclouds.relax-hostname=<true|false> (optional, tested: true)
    dcmProperty: jclouds.s3.virtual-host-buckets=<true|false> (optional, tested: false)
    dcmProperty: jclouds.strip-expect-header=<true|false> (optional, tested: true)

For debugging HTTP requests to the S3 provider, configure additional Loggers `org.jclouds` and `jclouds.headers` with level `DEBUG`.

For EMC-ECS-S3 and alternative client is available. Please refer to https://github.com/dcm4che/dcm4chee-arc-light/issues/434 for more information. Use:

    dcmURI: emc-ecs-s3:<endpoint>
    dcmProperty: identity=<access-key>
    dcmProperty: credential=<secret-key>
    dcmProperty: container=<bucket-name>
    dcmProperty: containerExists=<true|false> (optional, default: false)
    dcmProperty: emc-ecs-s3.streaming=<true|false> (optional, default: false)
    dcmProperty: emc-ecs-s3.URLConnectionClientHandler=<true|false> (optional, default: false)

For debugging HTTP requests to the S3 provider, configure additional Logger `com.emc.object` with level `DEBUG`.

For more information about S3 refer to: http://docs.aws.amazon.com/AmazonS3/latest/dev/Welcome.html 

To test the S3 provider from commandline, refer to: https://docs.minio.io/docs/minio-client-quickstart-guide.