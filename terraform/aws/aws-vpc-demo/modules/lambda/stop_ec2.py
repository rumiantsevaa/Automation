import boto3
import json
import os

ec2_client = boto3.client('ec2', region_name=os.environ['REGION'])

def lambda_handler(event, context):
    instance_id = os.environ['INSTANCE_ID']
    region = os.environ['REGION']
    
    try:
        # Check current state
        response = ec2_client.describe_instances(InstanceIds=[instance_id])
        instance = response['Reservations'][0]['Instances'][0]
        current_state = instance['State']['Name']
        
        if current_state == 'stopped':
            return {
                'statusCode': 200,
                'body': json.dumps({
                    'message': f'Instance {instance_id} is already stopped',
                    'instance_id': instance_id,
                    'state': current_state
                })
            }
        
        # Stop instance
        ec2_client.stop_instances(InstanceIds=[instance_id])
        
        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': f'Successfully stopped instance {instance_id}',
                'instance_id': instance_id,
                'region': region,
                'previous_state': current_state
            })
        }
    
    except Exception as e:
        return {
            'statusCode': 500,
            'body': json.dumps({
                'error': str(e),
                'instance_id': instance_id,
                'region': region
            })
        }
