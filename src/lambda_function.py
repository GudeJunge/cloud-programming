import json
import re
import boto3
import uuid
import os
from datetime import datetime, timezone

dynamodb = boto3.resource('dynamodb')
TABLE_NAME = os.environ.get('TABLE_NAME', 'cloud-programming-contacts')
table = dynamodb.Table(TABLE_NAME)
email_regex = re.compile(r"^[^\s@]+@[^\s@]+\.[^\s@]+$")

MESSAGE_MAX_LEN = 10_000


def lambda_handler(event, context):
    try:
        body = json.loads(event.get('body', '{}'))
        email = str(body.get('email', '')).strip()
        message = str(body.get('message', '')).strip()

        if not email:
            return {
                'statusCode': 400,
                'body': json.dumps({'message': 'Error: Email is required.'})
            }

        if not email_regex.match(email):
            return {
                'statusCode': 400,
                'body': json.dumps({'message': 'Error: Invalid email address.'})
            }

        if len(message) > MESSAGE_MAX_LEN:
            return {
                'statusCode': 400,
                'body': json.dumps({'message': f'Error: Message too long (max {MESSAGE_MAX_LEN} characters).'})
            }

        table.put_item(
            Item={
                'contact_id': str(uuid.uuid4()),
                'email': email,
                'message': message,
                'created_at': datetime.now(timezone.utc).isoformat(),
            }
        )

        return {
            'statusCode': 200,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({'message': 'Success! Your message has been saved.'})
        }
    except Exception as e:
        print("Error saving contact:", e)
        return {
            'statusCode': 500,
            'body': json.dumps({'message': 'Internal server error.'})
        }