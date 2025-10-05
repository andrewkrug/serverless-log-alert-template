.PHONY: deploy delete help validate

STACK_NAME ?= serverless-log-alert
REGION ?= us-east-1

help:
	@echo "Available targets:"
	@echo "  deploy       - Deploy the CloudFormation stack"
	@echo "  delete       - Delete the CloudFormation stack"
	@echo "  validate     - Validate the CloudFormation template"
	@echo ""
	@echo "Usage:"
	@echo "  make deploy LOG_GROUP_ARN=arn:aws:logs:REGION:ACCOUNT:log-group:LOG_GROUP_NAME"
	@echo "  make delete"
	@echo ""
	@echo "Optional parameters:"
	@echo "  STACK_NAME   - CloudFormation stack name (default: serverless-log-alert)"
	@echo "  REGION       - AWS region (default: us-east-1)"

validate:
	@echo "Validating CloudFormation template..."
	aws cloudformation validate-template \
		--template-body file://template.yaml \
		--region $(REGION)
	@echo "Template is valid!"

deploy:
ifndef LOG_GROUP_ARN
	@echo "Error: LOG_GROUP_ARN is required"
	@echo "Usage: make deploy LOG_GROUP_ARN=arn:aws:logs:REGION:ACCOUNT:log-group:LOG_GROUP_NAME"
	@exit 1
endif
	@echo "Deploying stack $(STACK_NAME) to region $(REGION)..."
	aws cloudformation deploy \
		--template-file template.yaml \
		--stack-name $(STACK_NAME) \
		--parameter-overrides LogGroupArn=$(LOG_GROUP_ARN) \
		--capabilities CAPABILITY_IAM \
		--region $(REGION)
	@echo "Deployment complete!"
	@echo ""
	@aws cloudformation describe-stacks \
		--stack-name $(STACK_NAME) \
		--region $(REGION) \
		--query 'Stacks[0].Outputs' \
		--output table

delete:
	@echo "Deleting stack $(STACK_NAME) from region $(REGION)..."
	aws cloudformation delete-stack \
		--stack-name $(STACK_NAME) \
		--region $(REGION)
	@echo "Waiting for stack deletion..."
	aws cloudformation wait stack-delete-complete \
		--stack-name $(STACK_NAME) \
		--region $(REGION)
	@echo "Stack deleted successfully!"
