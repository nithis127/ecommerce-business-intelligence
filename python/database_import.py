
import os
from pathlib import Path

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL


# Project paths
PROJECT_ROOT = Path(__file__).resolve().parent.parent
PROCESSED_DATA_DIR = PROJECT_ROOT / "datasets" / "processed"

# Load environment variables
load_dotenv(PROJECT_ROOT / ".env")

# Database configuration
connection_url = URL.create(
    drivername="mysql+pymysql",
    username=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD"),
    host=os.getenv("DB_HOST"),
    port=int(os.getenv("DB_PORT", 3306)),
    database=os.getenv("DB_NAME")
)

# Import configuration
CHUNK_SIZE = 5000
SQL_BATCH_SIZE = 1000

# Reverse foreign-key dependency order
CLEAR_ORDER = [
    "reviews",
    "payment_summary",
    "payments",
    "order_items",
    "orders",
    "products",
    "category_translation",
    "sellers",
    "customers",
    "geolocation",
    "geolocation_zip_lookup"
]

# Create SQLAlchemy engine
engine = create_engine(
    connection_url,
    pool_pre_ping=True
)


def clear_tables():
    """Delete existing records without dropping table structures."""

    print("\nClearing existing table records...")

    with engine.begin() as connection:
        for table_name in CLEAR_ORDER:
            connection.execute(
                text(f"DELETE FROM `{table_name}`")
            )
            print(f"{table_name}: cleared")

    print("\nAll tables cleared successfully!")


def import_table(table_name, csv_file, dtype=None):

    csv_path = PROCESSED_DATA_DIR / csv_file

    if not csv_path.exists():
        raise FileNotFoundError(f"CSV not found: {csv_path}")

    # Get source CSV row count
    csv_count = sum(
        len(chunk)
        for chunk in pd.read_csv(
            csv_path,
            dtype=dtype,
            chunksize=CHUNK_SIZE
        )
    )

    total_imported = 0

    # Read and import CSV in chunks
    for chunk in pd.read_csv(
        csv_path,
        dtype=dtype,
        chunksize=CHUNK_SIZE
    ):

        # Convert NaN and NaT values to Python None
        chunk = chunk.astype(object).where(
            pd.notna(chunk),
            None
        )

        chunk.to_sql(
            name=table_name,
            con=engine,
            if_exists="append",
            index=False,
            method="multi",
            chunksize=SQL_BATCH_SIZE
        )

        total_imported += len(chunk)

        print(
            f"{table_name}: "
            f"{total_imported:,}/{csv_count:,} rows imported"
        )

    # Validate database row count
    with engine.connect() as connection:
        db_count = connection.execute(
            text(f"SELECT COUNT(*) FROM `{table_name}`")
        ).scalar_one()

    if total_imported != csv_count or db_count != csv_count:
        raise RuntimeError(
            f"Validation failed for {table_name}: "
            f"CSV={csv_count}, "
            f"imported={total_imported}, "
            f"database={db_count}"
        )

    print(
        f"{table_name}: validation successful! "
        f"({db_count:,} rows)"
    )


# CSV import configuration
IMPORT_CONFIG = [
    {
        "table": "customers",
        "file": "customers.csv",
        "dtype": {"customer_zip_code_prefix": str}
    },
    {
        "table": "sellers",
        "file": "sellers.csv",
        "dtype": {"seller_zip_code_prefix": str}
    },
    {
        "table": "products",
        "file": "products.csv",
        "dtype": None
    },
    {
        "table": "category_translation",
        "file": "category_translation.csv",
        "dtype": None
    },
    {
        "table": "geolocation",
        "file": "geolocation.csv",
        "dtype": {"geolocation_zip_code_prefix": str}
    },
    {
        "table": "geolocation_zip_lookup",
        "file": "geolocation_zip_lookup.csv",
        "dtype": {"geolocation_zip_code_prefix": str}
    },
    {
        "table": "orders",
        "file": "orders.csv",
        "dtype": None
    },
    {
        "table": "order_items",
        "file": "order_items.csv",
        "dtype": None
    },
    {
        "table": "payments",
        "file": "payments.csv",
        "dtype": None
    },
    {
        "table": "payment_summary",
        "file": "payment_summary.csv",
        "dtype": None
    },
    {
        "table": "reviews",
        "file": "reviews.csv",
        "dtype": None
    }
]


if __name__ == "__main__":

    try:

        # Safety check
        if os.getenv("DB_NAME") != "ecommerce_bi":
            raise ValueError(
                "Unexpected database. Expected ecommerce_bi."
            )

        # Check all CSV files before clearing database
        for config in IMPORT_CONFIG:
            csv_path = PROCESSED_DATA_DIR / config["file"]

            if not csv_path.exists():
                raise FileNotFoundError(
                    f"CSV not found: {csv_path}"
                )

        # Clear all tables once
        clear_tables()

        # Import tables in parent-first order
        for config in IMPORT_CONFIG:

            print(f"\n{'=' * 50}")
            print(f"Starting import: {config['table']}")
            print(f"{'=' * 50}")

            import_table(
                table_name=config["table"],
                csv_file=config["file"],
                dtype=config["dtype"]
            )

        print("\nAll 11 table imports completed successfully!")

    except Exception as error:
        print(f"\nIMPORT FAILED: {error}")
        raise

    finally:
        engine.dispose()
