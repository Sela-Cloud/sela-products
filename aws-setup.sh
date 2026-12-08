#!/bin/bash
set -e

echo "Creating trust-policy.json..."
cat > trust-policy.json << 'EOF'
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "SelaGuardRole",
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::396913719519:user/SelaGuard"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

echo "Creating SelaGuardRole IAM role..."
aws iam create-role \
  --role-name SelaGuardRole \
  --assume-role-policy-document file://trust-policy.json \
  --path "/" \
  --max-session-duration 3600

echo "Attaching ReadOnlyAccess policy to SelaGuardRole..."
aws iam attach-role-policy \
  --role-name SelaGuardRole \
  --policy-arn arn:aws:iam::aws:policy/ReadOnlyAccess

# Clean up trust-policy.json
rm -f trust-policy.json

echo "AWS Onboarding complete!"
