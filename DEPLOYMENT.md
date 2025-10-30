# Deployment Guide

## Prerequisites

- Docker and Docker Compose installed
- Python 3.13.x (for local deployment)
- 4GB RAM minimum
- 2GB disk space for models

## Quick Start with Docker

### 1. Clone and Setup
\`\`\`bash
git clone <your-repo>
cd feedback-analysis
chmod +x deploy.sh
\`\`\`

### 2. Deploy
\`\`\`bash
./deploy.sh
\`\`\`

The application will be available at `http://localhost:8501`

## Local Deployment

### 1. Setup Environment
\`\`\`bash
chmod +x setup.sh
./setup.sh
source venv/bin/activate
\`\`\`

### 2. Generate Data and Run
\`\`\`bash
python scripts/data_generator.py
python scripts/run_pipeline.py
streamlit run app_enhanced.py
\`\`\`

## Production Deployment

### Environment Variables
Configure `.env.production`:
\`\`\`
LOG_LEVEL=WARNING
DEBUG=False
STREAMLIT_SERVER_HEADLESS=true
\`\`\`

### Using Nginx Reverse Proxy
The `docker-compose.yml` includes Nginx configuration for production:
- Handles SSL/TLS
- Load balancing
- Request routing
- Static file serving

### Monitoring
- Check logs: `docker-compose logs -f feedback-analysis`
- Health check: `curl http://localhost:8501/_stcore/health`
- Resource usage: `docker stats feedback-analysis`

## Scaling

### Horizontal Scaling
Use Docker Swarm or Kubernetes:
\`\`\`bash
docker service create --replicas 3 feedback-analysis:latest
\`\`\`

### Performance Tuning
- Adjust `BATCH_SIZE` in `.env`
- Increase `MAX_WORKERS` for parallel processing
- Use GPU support: Add `runtime: nvidia` to docker-compose.yml

## Troubleshooting

### Service won't start
\`\`\`bash
docker-compose logs feedback-analysis
\`\`\`

### Out of memory
- Reduce `BATCH_SIZE` in `.env`
- Increase container memory in `docker-compose.yml`

### Slow performance
- Check CPU/memory usage: `docker stats`
- Verify model cache is populated
- Check network connectivity

## Backup and Recovery

### Backup Data
\`\`\`bash
docker-compose exec feedback-analysis tar -czf /app/data/backup.tar.gz /app/data
\`\`\`

### Restore Data
\`\`\`bash
docker-compose exec feedback-analysis tar -xzf /app/data/backup.tar.gz -C /
\`\`\`

## Security

- Use `.env.production` with secure credentials
- Enable SSL/TLS in Nginx
- Restrict network access
- Regular security updates: `docker-compose pull && docker-compose up -d`
