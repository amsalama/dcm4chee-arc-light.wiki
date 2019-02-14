
Behaviour of update policy for already extracted attributes into the DB on Series/Study/Patient level, on receive of 
further instance of the entity. 

Enumerated values : 

- SUPPLEMENT : The attributes will be overwritten. _**Any extra attributes with not null values will be added**_.

- MERGE : The attributes will be overwritten. _**Any attributes with not null values, shall not be overwritten by 
attributes with null values**_.

- OVERWRITE : The attributes will be overwritten. _**Any attributes with not null values, shall be overwritten by 
attributes with null values**_.

- REPLACE : The attributes will be _**completely**_ overwritten.

- PRESERVE : The attributes will be preserved. _**Any extra attributes will be nullified**_.


If not configured, _**the attributes will not be updated**_.