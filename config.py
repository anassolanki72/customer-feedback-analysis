"""Configuration management for the feedback analysis system."""

import os
from pathlib import Path
from typing import Optional
import logging

class Config:
    """Base configuration."""
    
    # Paths
    BASE_DIR = Path(__file__).parent
    DATA_DIR = Path(os.getenv('DATA_DIR', './data'))
    LOGS_DIR = Path(os.getenv('LOGS_DIR', './logs'))
    MODEL_CACHE_DIR = Path(os.getenv('MODEL_CACHE_DIR', './models'))
    
    # Logging
    LOG_LEVEL = os.getenv('LOG_LEVEL', 'INFO')
    DEBUG = os.getenv('DEBUG', 'False').lower() == 'true'
    
    # Model settings
    BATCH_SIZE = int(os.getenv('BATCH_SIZE', '32'))
    MAX_WORKERS = int(os.getenv('MAX_WORKERS', '4'))
    
    # Performance
    TORCH_NUM_THREADS = int(os.getenv('TORCH_NUM_THREADS', '4'))
    TOKENIZERS_PARALLELISM = os.getenv('TOKENIZERS_PARALLELISM', 'false')
    
    @classmethod
    def setup_logging(cls) -> logging.Logger:
        """Setup logging configuration."""
        cls.LOGS_DIR.mkdir(parents=True, exist_ok=True)
        
        logging.basicConfig(
            level=getattr(logging, cls.LOG_LEVEL),
            format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
            handlers=[
                logging.FileHandler(cls.LOGS_DIR / 'app.log'),
                logging.StreamHandler()
            ]
        )
        
        return logging.getLogger(__name__)
    
    @classmethod
    def ensure_directories(cls) -> None:
        """Ensure all required directories exist."""
        for directory in [cls.DATA_DIR, cls.LOGS_DIR, cls.MODEL_CACHE_DIR]:
            directory.mkdir(parents=True, exist_ok=True)

class DevelopmentConfig(Config):
    """Development configuration."""
    DEBUG = True
    LOG_LEVEL = 'DEBUG'

class ProductionConfig(Config):
    """Production configuration."""
    DEBUG = False
    LOG_LEVEL = 'WARNING'

def get_config() -> Config:
    """Get configuration based on environment."""
    env = os.getenv('ENVIRONMENT', 'development')
    if env == 'production':
        return ProductionConfig()
    return DevelopmentConfig()
