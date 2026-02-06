# Start from the official n8n image
# Start from the n8n image
FROM n8nio/n8n:latest

# IMPORTANT: Switch to root to use apk
USER root

# 1. Update and install AWS CLI and dependencies
# In Alpine, aws-cli is available in the community repo
RUN apk add --no-cache \
    curl \
    unzip \
    aws-cli

# 2. Install your node packages
RUN npm install -g pdf-lib

# 3. Fix the permission issue for the n8n config folder
# We ensure /home/node/.n8n exists and is owned by the 'node' user
RUN mkdir -p /home/node/.n8n && chown -R node:node /home/node/.n8n

# Switch back to the node user for security
USER node

# Set n8n environment variables
ENV NODE_FUNCTION_ALLOW_EXTERNAL=pdf-lib
ENV NODE_FUNCTION_ALLOW_BUILTIN=fs,path