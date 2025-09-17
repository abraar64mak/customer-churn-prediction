#!/bin/bash

# Customer Churn Prediction Project Setup Script
# Automates the complete project setup for GitHub deployment

set -e

echo "🚀 Setting up Customer Churn Prediction and Behavioral Analysis Project"
echo "========================================================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

# Check prerequisites
check_prerequisites() {
    print_header "Checking prerequisites..."
    
    command -v docker >/dev/null 2>&1 || { print_error "Docker is required but not installed. Aborting."; exit 1; }
    command -v docker-compose >/dev/null 2>&1 || { print_error "Docker Compose is required but not installed. Aborting."; exit 1; }
    command -v node >/dev/null 2>&1 || { print_error "Node.js is required but not installed. Aborting."; exit 1; }
    command -v python3 >/dev/null 2>&1 || { print_error "Python 3 is required but not installed. Aborting."; exit 1; }
    command -v git >/dev/null 2>&1 || { print_error "Git is required but not installed. Aborting."; exit 1; }
    
    print_status "All prerequisites found!"
}

# Create project structure
create_project_structure() {
    print_header "Creating project structure..."
    
    # Main directories
    mkdir -p {airflow/{dags,plugins,logs},dbt/{models/{staging,intermediate,marts},macros,tests}}
    mkdir -p {ml_pipeline,dashboard/{components,pages,lib,public}}
    mkdir -p {api,streaming,infrastructure/{docker,k8s,terraform}}
    mkdir -p {tests/{unit,integration,e2e},docs,data,models}
    mkdir -p {monitoring/{prometheus,grafana/{dashboards,datasources}},sql}
    
    print_status "Project structure created!"
}

# Generate configuration files
generate_configs() {
    print_header "Generating configuration files..."
    
    # Environment file
    cat > .env << 'EOF'
# Database Configuration
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/churn_analytics
POSTGRES_DB=churn_analytics
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres

# Redis Configuration
REDIS_URL=redis://localhost:6379/0

# Airflow Configuration
AIRFLOW__CORE__EXECUTOR=LocalExecutor
AIRFLOW__CORE__DAGS_ARE_PAUSED_AT_CREATION=true
AIRFLOW__CORE__LOAD_EXAMPLES=false

# Next.js Configuration
NEXTAUTH_SECRET=your-secret-key-change-in-production
NEXTAUTH_URL=http://localhost:3000

# API Configuration
API_HOST=0.0.0.0
API_PORT=8000
MODEL_PATH=/app/models/churn_model.pkl

# Kafka Configuration
KAFKA_BOOTSTRAP_SERVERS=localhost:9092

# Monitoring
PROMETHEUS_PORT=9090
GRAFANA_PORT=3001
GRAFANA_ADMIN_PASSWORD=admin
EOF

    # Example environment file
    cp .env .env.example
    
    # Requirements.txt for Python
    cat > requirements.txt << 'EOF'
# Data Processing
pandas==2.0.3
numpy==1.24.3
scipy==1.10.1

# Machine Learning
scikit-learn==1.3.0
xgboost==1.7.6
lightgbm==4.0.0
joblib==1.3.1

# Data Engineering
apache-airflow==2.6.3
dbt-core==1.5.6
dbt-postgres==1.5.6

# API Framework
fastapi==0.100.1
uvicorn==0.23.1
pydantic==2.1.1

# Database
psycopg2-binary==2.9.7
sqlalchemy==2.0.19
alembic==1.11.1

# Streaming
kafka-python==2.0.2
confluent-kafka==2.2.0

# Monitoring & Logging
prometheus-client==0.17.1
structlog==23.1.0

# Utilities
python-dotenv==1.0.0
click==8.1.6
tqdm==4.65.0
requests==2.31.0

# Testing
pytest==7.4.0
pytest-cov==4.1.0
pytest-mock==3.11.1

# Security
cryptography==41.0.3
bcrypt==4.0.1
EOF

    # Package.json for Dashboard
    cat > dashboard/package.json << 'EOF'
{
  "name": "churn-dashboard",
  "version": "1.0.0",
  "description": "Customer Churn Analytics Dashboard",
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start",
    "lint": "next lint",
    "test": "jest",
    "test:watch": "jest --watch",
    "test:e2e": "playwright test"
  },
  "dependencies": {
    "next": "13.4.12",
    "react": "18.2.0",
    "react-dom": "18.2.0",
    "react-plotly.js": "2.6.0",
    "plotly.js": "2.24.1",
    "tailwindcss": "3.3.3",
    "lucide-react": "0.263.1",
    "recharts": "2.7.2",
    "@radix-ui/react-tabs": "1.0.4",
    "@radix-ui/react-card": "1.0.4",
    "@radix-ui/react-badge": "1.0.4",
    "@radix-ui/react-button": "1.0.4",
    "next-auth": "4.22.3",
    "swr": "2.2.0",
    "axios": "1.4.0"
  },
  "devDependencies": {
    "typescript": "5.1.6",
    "@types/react": "18.2.15",
    "@types/react-dom": "18.2.7",
    "@types/react-plotly.js": "2.6.0",
    "eslint": "8.45.0",
    "eslint-config-next": "13.4.12",
    "jest": "29.6.2",
    "@testing-library/react": "13.4.0",
    "@playwright/test": "1.36.2",
    "autoprefixer": "10.4.14",
    "postcss": "8.4.27"
  }
}
EOF

    # Dockerfile for Airflow
    cat > airflow/Dockerfile << 'EOF'
FROM apache/airflow:2.6.3

USER root

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    && rm -rf /var/lib/apt/lists/*

USER airflow

# Install Python dependencies
COPY requirements.txt /requirements.txt
RUN pip install --no-cache-dir -r /requirements.txt

# Install dbt
RUN pip install dbt-core dbt-postgres
EOF

    # Dockerfile for ML Pipeline
    cat > ml_pipeline/Dockerfile << 'EOF'
FROM python:3.9-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . .

CMD ["python", "model_training.py"]
EOF

    # Dockerfile for Dashboard
    cat > dashboard/Dockerfile << 'EOF'
FROM node:18-alpine

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm ci --only=production

# Copy source code
COPY . .

# Build the application
RUN npm run build

EXPOSE 3000

CMD ["npm", "start"]
EOF

    # Dockerfile for API
    cat > api/Dockerfile << 'EOF'
FROM python:3.9-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . .

EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
EOF

    print_status "Configuration files generated!"
}

# Initialize database
init_database() {
    print_header "Creating database initialization script..."
    
    cat > sql/init.sql << 'EOF'
-- Customer Churn Analytics Database Schema

-- Create schemas
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS intermediate;
CREATE SCHEMA IF NOT EXISTS marts;
CREATE SCHEMA IF NOT EXISTS ml_features;

-- Create staging tables
CREATE TABLE IF NOT EXISTS staging.raw_customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    email VARCHAR(255),
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    account_created_date TIMESTAMP,
    subscription_tier VARCHAR(50),
    total_spent DECIMAL(10,2),
    last_login_date TIMESTAMP,
    last_purchase_date TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.raw_events (
    event_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    event_type VARCHAR(100),
    event_timestamp TIMESTAMP,
    session_id VARCHAR(100),
    page_url TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.raw_support_tickets (
    ticket_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    issue_type VARCHAR(100),
    priority VARCHAR(20),
    status VARCHAR(50),
    created_date TIMESTAMP,
    resolved_date TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create marts tables
CREATE TABLE IF NOT EXISTS marts.customer_features_final (
    customer_id VARCHAR(50) PRIMARY KEY,
    recency_score DECIMAL(5,2),
    frequency_score DECIMAL(5,2),
    monetary_value DECIMAL(10,2),
    support_ticket_ratio DECIMAL(5,4),
    engagement_trend DECIMAL(5,2),
    payment_behavior DECIMAL(5,2),
    product_usage_intensity DECIMAL(5,2),
    churn_probability DECIMAL(5,4),
    risk_segment VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_customers_email ON staging.raw_customers(email);
CREATE INDEX IF NOT EXISTS idx_events_customer_id ON staging.raw_events(customer_id);
CREATE INDEX IF NOT EXISTS idx_events_timestamp ON staging.raw_events(event_timestamp);
CREATE INDEX IF NOT EXISTS idx_tickets_customer_id ON staging.raw_support_tickets(customer_id);
CREATE INDEX IF NOT EXISTS idx_features_risk_segment ON marts.customer_features_final(risk_segment);
CREATE INDEX IF NOT EXISTS idx_features_churn_prob ON marts.customer_features_final(churn_probability);

-- Insert sample data for testing
INSERT INTO staging.raw_customers (customer_id, email, first_name, last_name, account_created_date, subscription_tier, total_spent, last_login_date, last_purchase_date)
VALUES 
    ('cust_001', 'john.doe@example.com', 'John', 'Doe', '2023-01-15', 'premium', 1250.00, '2024-09-08', '2024-09-05'),
    ('cust_002', 'jane.smith@example.com', 'Jane', 'Smith', '2023-03-20', 'basic', 450.00, '2024-08-15', '2024-08-10'),
    ('cust_003', 'bob.johnson@example.com', 'Bob', 'Johnson', '2023-06-10', 'enterprise', 5500.00, '2024-09-09', '2024-09-07')
ON CONFLICT (customer_id) DO NOTHING;
EOF

    print_status "Database initialization script created!"
}

# Create monitoring configuration
create_monitoring_config() {
    print_header "Creating monitoring configuration..."
    
    # Prometheus configuration
    cat > monitoring/prometheus.yml << 'EOF'
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']

  - job_name: 'airflow'
    static_configs:
      - targets: ['airflow-webserver:8080']

  - job_name: 'api'
    static_configs:
      - targets: ['prediction-api:8000']

  - job_name: 'dashboard'
    static_configs:
      - targets: ['dashboard:3000']
EOF

    # Grafana datasource configuration
    cat > monitoring/grafana/datasources/prometheus.yml << 'EOF'
apiVersion: 1

datasources:
  - name: Prometheus
    type: prometheus
    access: proxy
    url: http://prometheus:9090
    isDefault: true
EOF

    print_status "Monitoring configuration created!"
}

# Create GitHub Actions workflow
create_github_actions() {
    print_header "Creating GitHub Actions workflow..."
    
    mkdir -p .github/workflows
    
    cat > .github/workflows/ci-cd.yml << 'EOF'
name: CI/CD Pipeline

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

env:
  PYTHON_VERSION: '3.9'
  NODE_VERSION: '18'

jobs:
  test-python:
    runs-on: ubuntu-latest
    
    services:
      postgres:
        image: postgres:14
        env:
          POSTGRES_PASSWORD: postgres
          POSTGRES_DB: test_churn_analytics
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
        ports:
          - 5432:5432
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Set up Python
      uses: actions/setup-python@v4
      with:
        python-version: ${{ env.PYTHON_VERSION }}
    
    - name: Cache pip dependencies
      uses: actions/cache@v3
      with:
        path: ~/.cache/pip
        key: ${{ runner.os }}-pip-${{ hashFiles('**/requirements.txt') }}
        restore-keys: |
          ${{ runner.os }}-pip-
    
    - name: Install dependencies
      run: |
        python -m pip install --upgrade pip
        pip install -r requirements.txt
        pip install pytest pytest-cov
    
    - name: Run tests
      env:
        DATABASE_URL: postgresql://postgres:postgres@localhost:5432/test_churn_analytics
      run: |
        pytest tests/ --cov=. --cov-report=xml
    
    - name: Upload coverage to Codecov
      uses: codecov/codecov-action@v3
      with:
        file: ./coverage.xml

  test-frontend:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Set up Node.js
      uses: actions/setup-node@v3
      with:
        node-version: ${{ env.NODE_VERSION }}
        cache: 'npm'
        cache-dependency-path: dashboard/package-lock.json
    
    - name: Install dependencies
      working-directory: ./dashboard
      run: npm ci
    
    - name: Run linting
      working-directory: ./dashboard
      run: npm run lint
    
    - name: Run tests
      working-directory: ./dashboard
      run: npm test
    
    - name: Build application
      working-directory: ./dashboard
      run: npm run build

  integration-tests:
    runs-on: ubuntu-latest
    needs: [test-python, test-frontend]
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Build and run services
      run: |
        docker-compose -f docker-compose.test.yml up -d
        sleep 30
    
    - name: Run integration tests
      run: |
        docker-compose -f docker-compose.test.yml exec -T ml-training python -m pytest tests/integration/
    
    - name: Cleanup
      run: |
        docker-compose -f docker-compose.test.yml down -v

  security-scan:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Run Trivy vulnerability scanner
      uses: aquasecurity/trivy-action@master
      with:
        scan-type: 'fs'
        scan-ref: '.'
        format: 'sarif'
        output: 'trivy-results.sarif'
    
    - name: Upload Trivy scan results to GitHub Security tab
      uses: github/codeql-action/upload-sarif@v2
      with:
        sarif_file: 'trivy-results.sarif'

  deploy:
    runs-on: ubuntu-latest
    needs: [test-python, test-frontend, integration-tests]
    if: github.ref == 'refs/heads/main'
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Deploy to production
      run: |
        echo "Deploying to production..."
        # Add your deployment commands here
EOF

    print_status "GitHub Actions workflow created!"
}

# Create documentation
create_documentation() {
    print_header "Creating documentation..."
    
    # Architecture documentation
    cat > docs/architecture.md << 'EOF'
# Architecture Overview

## System Architecture

The Customer Churn Prediction system follows a modern data engineering architecture with the following components:

### Data Layer
- **PostgreSQL**: Primary data warehouse for structured data
- **Redis**: Caching layer for real-time predictions
- **Kafka**: Streaming platform for real-time data ingestion

### Processing Layer
- **Apache Airflow**: Workflow orchestration and scheduling
- **DBT**: Data transformation and modeling
- **Python ML Pipeline**: Feature engineering and model training

### Application Layer
- **FastAPI**: REST API for predictions and data access
- **Next.js Dashboard**: Interactive analytics dashboard
- **Stream Processor**: Real-time event processing

### Infrastructure
- **Docker**: Containerization
- **Kubernetes**: Container orchestration (production)
- **Prometheus/Grafana**: Monitoring and alerting

## Data Flow

1. Raw data ingested from multiple sources (CRM, web analytics, support)
2. Airflow orchestrates daily ETL processes
3. DBT transforms raw data into analytics-ready features
4. ML pipeline trains and updates churn prediction models
5. Real-time predictions served via API
6. Dashboard provides interactive analytics and insights

## Security & Compliance

- PII data automatically identified and masked
- End-to-end encryption for sensitive data
- Audit trails for all data transformations
- Role-based access control
EOF

    # API documentation
    cat > docs/api.md << 'EOF'
# API Documentation

## Base URL
```
http://localhost:8000
```

## Authentication
All API endpoints require authentication via API key header:
```
Authorization: Bearer YOUR_API_KEY
```

## Endpoints

### Predict Churn Probability
```http
POST /api/v1/predict/churn
```

**Request Body:**
```json
{
  "customers": [
    {
      "customer_id": "cust_123",
      "account_age_days": 365,
      "total_logins": 150,
      "total_purchases": 25,
      "total_spent": 1250.00,
      "support_tickets": 2
    }
  ]
}
```

**Response:**
```json
{
  "predictions": [
    {
      "customer_id": "cust_123",
      "churn_probability": 0.23,
      "risk_segment": "Low",
      "confidence": 0.87
    }
  ]
}
```

### Get Customer Risk Segments
```http
GET /api/v1/customers/risk-segments
```

### Batch Prediction
```http
POST /api/v1/predict/batch
```

### Model Metrics
```http
GET /api/v1/model/metrics
```
EOF

    print_status "Documentation created!"
}

# Create test files
create_tests() {
    print_header "Creating test structure..."
    
    # Unit test example
    cat > tests/unit/test_ml_pipeline.py << 'EOF'
import pytest
import pandas as pd
import numpy as np
from ml_pipeline.feature_engineering import ChurnPredictor

class TestChurnPredictor:
    def setup_method(self):
        self.predictor = ChurnPredictor()
    
    def test_feature_engineering(self):
        # Create sample data
        data = pd.DataFrame({
            'customer_id': ['cust_1', 'cust_2'],
            'account_age_days': [100, 200],
            'total_logins': [50, 100],
            'total_purchases': [5, 10],
            'total_spent': [500, 1000],
            'last_30_days_spent': [50, 100],
            'support_tickets': [1, 2],
            'features_used': [5, 8],
            'total_features': [10, 10],
            'total_session_time': [1000, 2000],
            'subscription_tier': ['basic', 'premium'],
            'last_login_date': ['2024-09-01', '2024-09-05'],
            'last_purchase_date': ['2024-08-15', '2024-09-01']
        })
        
        result = self.predictor.engineer_features(data)
        
        # Check that new features were created
        assert 'recency_score' in result.columns
        assert 'frequency_score' in result.columns
        assert 'monetary_score' in result.columns
        assert len(result) == 2
EOF

    # Integration test example
    cat > tests/integration/test_api.py << 'EOF'
import pytest
import requests
import json

class TestChurnAPI:
    def setup_method(self):
        self.base_url = "http://localhost:8000"
    
    def test_predict_churn(self):
        payload = {
            "customers": [
                {
                    "customer_id": "test_customer",
                    "account_age_days": 365,
                    "total_logins": 150,
                    "total_purchases": 25,
                    "total_spent": 1250.00,
                    "support_tickets": 2
                }
            ]
        }
        
        response = requests.post(
            f"{self.base_url}/api/v1/predict/churn",
            json=payload
        )
        
        assert response.status_code == 200
        data = response.json()
        assert "predictions" in data
        assert len(data["predictions"]) == 1
        assert "churn_probability" in data["predictions"][0]
EOF

    print_status "Test structure created!"
}

# Main setup function
main_setup() {
    print_header "Starting complete project setup..."
    
    check_prerequisites
    create_project_structure
    generate_configs
    init_database
    create_monitoring_config
    create_github_actions
    create_documentation
    create_tests
    
    # Create gitignore
    cat > .gitignore << 'EOF'
# Environment variables
.env
.env.local
.env.production

# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
build/
develop-eggs/
dist/
downloads/
eggs/
.eggs/
lib/
lib64/
parts/
sdist/
var/
wheels/
*.egg-info/
.installed.cfg
*.egg

# Virtual environments
venv/
env/
ENV/

# IDEs
.vscode/
.idea/
*.swp
*.swo

# Logs
*.log
logs/
airflow/logs/

# Data files
data/raw/
data/processed/
*.csv
*.parquet

# Models
models/*.pkl
models/*.joblib

# Database
*.db
*.sqlite3

# Node.js
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*
.next/
out/

# Docker
.docker/

# OS
.DS_Store
Thumbs.db

# Coverage
.coverage
htmlcov/
coverage.xml

# Pytest
.pytest_cache/

# Jupyter
.ipynb_checkpoints/
EOF

    # Create README.md
    echo "# Customer Churn Prediction and Behavioral Analysis" > README.md
    echo "" >> README.md
    echo "Please see the full README in the artifacts above for complete project documentation." >> README.md
    
    print_status "Project setup completed successfully!"
    echo ""
    echo "🎉 Your Customer Churn Prediction project is ready!"
    echo ""
    echo "Next steps:"
    echo "1. Initialize git repository: git init"
    echo "2. Add files: git add ."
    echo "3. Initial commit: git commit -m 'Initial project setup'"
    echo "4. Create GitHub repository and push"
    echo "5. Start services: docker-compose up -d"
    echo "6. Access dashboard: http://localhost:3000"
    echo "7. Access Airflow: http://localhost:8080 (admin/admin)"
    echo ""
    echo "For detailed instructions, see the README.md file."
}

# Run main setup
main_setup
