odoo19-docker-production/
├── .git/                          # Git internals (auto-created)
├── .gitignore                     # Git ignore rules
├── README.md                      # Project overview
├── LICENSE                        # License file
├── CONTRIBUTING.md                # Contribution guidelines
├── CHANGELOG.md                   # Version history
│
├── docs/                          # Documentation
│   ├── DEPLOYMENT.md              # Deployment procedures
│   ├── COMMANDS.md                # Command reference
│   ├── SECURITY.md                # Security guidelines
│   ├── TROUBLESHOOTING.md         # Troubleshooting guide
│   ├── SSL-TLS.md                 # SSL setup guide
│   ├── ARCHITECTURE.md            # System architecture
│   └── DEVELOPMENT.md             # Development guide
│
├── scripts/                       # Utility scripts
│   ├── run.sh                     # Main deployment script
│   ├── backup.sh                  # Backup script template
│   ├── restore.sh                 # Restore script
│   └── health-check.sh            # Health verification
│
├── docker/                        # Docker-related files
│   ├── Dockerfile                 # Custom Dockerfile (if needed)
│   └── docker-compose.yml         # Service composition
│
├── nginx/                         # Nginx configuration
│   ├── nginx.conf                 # Main Nginx config
│   ├── conf.d/
│   │   └── odoo.conf.template     # Odoo reverse proxy config
│   └── ssl/
│       ├── README.md              # SSL setup instructions
│       └── .gitkeep               # Placeholder (certs not in git)
│
├── etc/                           # Application configuration
│   ├── odoo.conf.template         # Odoo config template
│   ├── entrypoint.sh              # Container entrypoint
│   └── requirements.txt           # Python dependencies
│
├── addons/                        # Custom Odoo modules
│   ├── README.md                  # Addons documentation
│   ├── .gitkeep                   # Placeholder
│   └── example_module/            # Example custom module
│       ├── __init__.py
│       ├── __manifest__.py
│       └── models/
│
├── backup-templates/              # Backup script examples
│   ├── backup.sh.example          # Backup example
│   └── restore.sh.example         # Restore example
│
├── examples/                      # Example configurations
│   ├── .env.example               # .env template (SECRETS NOT HERE!)
│   ├── docker-compose.override.yml.example
│   └── odoo.conf.example          # Configuration example
│
└── tests/                         # Tests (optional)
    ├── test_docker.sh             # Docker health tests
    └── test_connectivity.sh       # Connectivity tests