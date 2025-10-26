FROM node:20-slim

# Install Claude Code CLI
RUN npm install -g @anthropic-ai/claude-code

# Set working directory
WORKDIR /workspace

# Copy entire project
COPY . .

# Initialize subagent library
RUN git submodule update --init --recursive || true

# Set environment variable for API key (will be provided at runtime)
ENV ANTHROPIC_API_KEY=""

# Expose any ports if needed
# EXPOSE 8080

# Default command
CMD ["bash"]

# To run:
# docker build -t ultimate-claude-workspace .
# docker run -it -e ANTHROPIC_API_KEY='your-key' ultimate-claude-workspace claude
