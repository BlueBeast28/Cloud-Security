export async function awsClients(c){
 const {DynamoDBClient}=await import('@aws-sdk/client-dynamodb');
 const {DynamoDBDocumentClient}=await import('@aws-sdk/lib-dynamodb');
 const {S3Client}=await import('@aws-sdk/client-s3');
 return {db:DynamoDBDocumentClient.from(new DynamoDBClient({region:c.region}),{marshallOptions:{removeUndefinedValues:true}}),s3:new S3Client({region:c.region})};
}
