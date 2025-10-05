# Serverless Log Alert Template

A simple serverless workflow that automatically tags EC2 instances when sudo sessions are detected in CloudWatch Logs.

## Overview

This project demonstrates a defensive security pattern using AWS serverless technologies. When a user executes `sudo` on an EC2 instance, the system automatically tags that instance as "tainted" for further investigation or automated response.

## Architecture

```
CloudWatch Logs (/var/log/secure)
    ↓
Subscription Filter (sudo_session_trigger)
    ↓
Lambda Function (Python 3.13)
    ↓
EC2 Tagging (state=tainted)
```

## Prerequisites

- AWS CLI configured with appropriate credentials
- An existing CloudWatch Log Group (e.g., from EC2 instances shipping `/var/log/secure`)
- Make utility installed

## Deployment

Deploy the stack with a single command:

```bash
make deploy LOG_GROUP_ARN=arn:aws:logs:us-east-1:123456789012:log-group:/aws/ec2/secure
```

Optional parameters:
- `STACK_NAME` - CloudFormation stack name (default: `serverless-log-alert`)
- `REGION` - AWS region (default: `us-east-1`)

Example with custom parameters:
```bash
make deploy LOG_GROUP_ARN=arn:aws:logs:us-west-2:123456789012:log-group:/var/log/secure STACK_NAME=my-alert-stack REGION=us-west-2
```

## Cleanup

Delete the stack:

```bash
make delete
```

## How It Works

1. **Log Monitoring**: A CloudWatch Logs subscription filter watches for the pattern `pam_unix(sudo:session)` in the `/var/log/secure` log stream
2. **Event Triggering**: When the pattern matches, CloudWatch Logs triggers the Lambda function with base64-encoded, gzipped JSON data
3. **Payload Processing**: Lambda decodes and decompresses the log data
4. **Instance ID Extraction**: The function searches log messages for EC2 instance IDs using regex pattern `i-[a-f0-9]{8,17}`
5. **Auto-Tagging**: Matching instances are automatically tagged with `state=tainted`

## Components

- **template.yaml**: CloudFormation template defining all AWS resources
- **Makefile**: Deployment and cleanup automation
- **LICENSE**: MIT License

## IAM Permissions

The Lambda function is granted:
- Basic Lambda execution (CloudWatch Logs write)
- `ec2:CreateTags` - Tag EC2 instances
- `ec2:DescribeInstances` - Verify instance existence

## Testing

To test the setup:

1. SSH into an EC2 instance that logs to your monitored log group
2. Execute a `sudo` command
3. Check CloudWatch Logs for the Lambda execution
4. Verify the instance now has the tag `state=tainted`

---

## Learning Lab: Key Takeaways

### What You Learned

1. **Event-Driven Security**: How to build reactive security controls that automatically respond to suspicious activities without human intervention

2. **CloudWatch Logs Integration**:
   - Subscription filters enable real-time log processing
   - Filter patterns allow precise matching of security-relevant events
   - Lambda receives compressed, encoded payloads that require proper decoding

3. **Serverless Architecture Benefits**:
   - No servers to manage or patch
   - Automatic scaling based on log volume
   - Pay only for actual executions
   - Reduced attack surface

4. **Infrastructure as Code**: CloudFormation templates make security controls:
   - Repeatable across environments
   - Version-controlled
   - Auditable
   - Easy to deploy and tear down

5. **Defensive Security Patterns**:
   - Automatic asset tagging for incident response
   - Detection of privilege escalation indicators
   - Creating audit trails for security events
   - Enabling downstream automated response workflows

### Real-World Applications

This pattern can be extended to:
- Quarantine compromised instances by moving them to isolated security groups
- Trigger SNS notifications to security teams
- Create ServiceNow/Jira tickets automatically
- Initiate memory dumps or forensic snapshots
- Revoke IAM instance profile credentials
- Integrate with SIEM systems

### Conclusion

You've built a foundational serverless security automation workflow. This demonstrates how cloud-native services can create powerful defensive capabilities with minimal code and infrastructure. The pattern of **detect → decode → decide → act** is fundamental to security automation at scale.

**Key Insight**: By combining CloudWatch Logs, Lambda, and EC2 tagging, you can build sophisticated security responses that execute in milliseconds—far faster than any human could react. This "shift left" approach to security makes your infrastructure self-defending.

## License

MIT License - see [LICENSE](LICENSE) file for details
