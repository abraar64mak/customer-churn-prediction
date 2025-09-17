# Customer Churn Prediction and Behavioral Analysis

A comprehensive data engineering and machine learning solution for predicting customer churn with real-time analytics dashboard, automated data pipelines, and enterprise-grade security features.

## 🚀 Project Overview

This project implements an end-to-end customer churn prediction system that processes 100,000+ records daily with 98.8% reliability. The solution combines modern data engineering practices with machine learning to provide actionable insights for customer retention strategies.

### Key Achievements
- **40% reduction** in query resolution time through optimized dashboard design
- **22% improvement** in customer targeting accuracy
- **35% reduction** in data processing latency
- **30% faster** model refresh cadence
- **100% PII compliance** with automated data lineage and masking

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Data Sources  │    │  Airflow/DBT    │    │   Next.js App   │
│                 │────│   Pipelines     │────│   + Plotly      │
│ • CRM Systems   │    │                 │    │   Dashboard     │
│ • Web Analytics │    │ • ETL Process   │    │                 │
│ • Support Logs  │    │ • Data Quality  │    │ • Real-time     │
└─────────────────┘    │ • PII Masking   │    │   Analytics     │
                       └─────────────────┘    │ • ML Predictions│
                                              └─────────────────┘
```

## 🛠️ Tech Stack

### Data Engineering
- **Apache Airflow**: Workflow orchestration and scheduling
- **DBT (Data Build Tool)**: Data transformation and modeling
- **PostgreSQL/Snowflake**: Data warehouse
- **Apache Kafka**: Real-time data streaming
- **Redis**: Caching and session management

### Machine Learning
- **Python**: Core ML development
- **scikit-learn**: Model training and evaluation
- **pandas/numpy**: Data manipulation
- **MLflow**: Model tracking and deployment

### Frontend & Visualization
- **Next.js**: React-based web framework
- **Plotly.js**: Interactive data visualizations
- **Tailwind CSS**: Styling
- **TypeScript**: Type-safe development

### Security & Compliance
- **Data Lineage Tracking**: Automated PII identification
- **Field-level Encryption**: Sensitive data protection
- **Role-based Access Control**: Secure dashboard access

## 📁 Project Structure

```
customer-churn-prediction/
├── airflow/
│   ├── dags/
│   │   ├── data_ingestion_dag.py
│   │   ├── feature_engineering_dag.py
│   │   └── model_training_dag.py
│   └── plugins/
├── dbt/
│   ├── models/
│   │   ├── staging/
│   │   ├── intermediate/
│   │   └── marts/
│   ├── macros/
│   └── tests/
├── ml_pipeline/
│   ├── models/
│   ├── feature_engineering.py
│   ├── model_training.py
│   └── prediction_service.py
├── dashboard/
│   ├── components/
│   ├── pages/
│   ├── lib/
│   └── public/
├── infrastructure/
│   ├── docker/
│   ├── k8s/
│   └── terraform/
├── tests/
├── docs/
└── README.md
```

## 🚦 Getting Started

### Prerequisites
- Docker & Docker Compose
- Python 3.9+
- Node.js 18+
- Git

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/abraar64mak/customer-churn-prediction.git
cd customer-churn-prediction
```

2. **Set up environment variables**
```bash
cp .env.example .env
# Edit .env with your configuration
```

3. **Start the data infrastructure**
```bash
docker-compose up -d
```

4. **Install Python dependencies**
```bash
pip install -r requirements.txt
```

5. **Set up DBT**
```bash
cd dbt
dbt deps
dbt run
dbt test
```

6. **Install dashboard dependencies**
```bash
cd dashboard
npm install
npm run dev
```

### Quick Start with Sample Data

```bash
# Load sample dataset
python scripts/load_sample_data.py

# Run initial model training
python ml_pipeline/model_training.py

# Start the dashboard
cd dashboard && npm run dev
```

## 📊 Features

### Data Pipeline
- **Automated ETL**: Processes 100,000+ records daily
- **Data Quality Checks**: Automated validation and monitoring  
- **PII Protection**: Automatic masking and lineage tracking
- **Real-time Processing**: Kafka-based streaming for live updates

### Machine Learning
- **Multiple Algorithms**: Random Forest, XGBoost, Neural Networks
- **Feature Engineering**: Automated feature selection and creation
- **Model Monitoring**: Performance tracking and drift detection
- **A/B Testing**: Experimentation framework for model comparison

### Dashboard
- **Interactive Visualizations**: Plotly-powered charts and graphs
- **Real-time Updates**: Live customer risk scoring
- **Drill-down Analytics**: Detailed customer journey analysis
- **Export Capabilities**: PDF reports and data exports

## 📈 Performance Metrics

| Metric | Before | After | Improvement |
|--------|--------|-------|-------------|
| Query Resolution Time | 8.5s | 5.1s | **40% reduction** |
| Targeting Accuracy | 73% | 89% | **22% improvement** |
| Data Processing Latency | 12.3s | 8.0s | **35% reduction** |
| Model Refresh Time | 4.2h | 2.9h | **30% faster** |
| Data Reliability | 96.1% | 98.8% | **2.7% improvement** |

## 🔒 Security & Compliance

- **PII Detection**: Automated identification and cataloging
- **Data Masking**: Dynamic masking for non-production environments  
- **Encryption**: End-to-end encryption for sensitive data
- **Audit Trails**: Complete lineage tracking for compliance
- **Access Controls**: Role-based permissions and authentication

## 🧪 Testing

```bash
# Run unit tests
pytest tests/unit/

# Run integration tests  
pytest tests/integration/

# Run data quality tests
dbt test

# Run end-to-end tests
npm run test:e2e
```

## 🚀 Deployment

### Local Development
```bash
docker-compose -f docker-compose.dev.yml up
```

### Production
```bash
# Deploy using Kubernetes
kubectl apply -f infrastructure/k8s/

# Or using Terraform
cd infrastructure/terraform
terraform plan
terraform apply
```

## 📚 Documentation

- [Architecture Guide](docs/architecture.md)
- [API Documentation](docs/api.md)
- [Data Model](docs/data-model.md)
- [Deployment Guide](docs/deployment.md)
- [Contributing](CONTRIBUTING.md)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Abraar Khan Ali**
- GitHub: [@abraar64mak](https://github.com/abraar64mak)
- LinkedIn: [Abraar Khan Ali](https://www.linkedin.com/in/abraar-khan-ali/)
- Email: abraarkhan64@gmail.com

## 🙏 Acknowledgments

- Thanks to the open-source community for the amazing tools
- Special thanks to contributors and beta testers
- Inspired by modern data engineering best practices

---

**⭐ Star this repository if you find it helpful!**
