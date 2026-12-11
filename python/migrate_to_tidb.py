
import os
import ssl
import sys
from pathlib import Path

import pymysql
from dotenv import load_dotenv
from pymysql.cursors import SSCursor


# --------------------------------------------------
# 1. PROJECT CONFIGURATION
# --------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parent.parent
load_dotenv(PROJECT_ROOT / ".env")

ENV_FILE = PROJECT_ROOT / ".env"

TABLES = [
    "customers",
    "sellers",
    "products",
    "category_translation",
    "geolocation",
    "geolocation_zip_lookup",
    "orders",
    "order_items",
    "payments",
    "payment_summary",
    "reviews",
]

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
    "geolocation_zip_lookup",
]

BATCH_SIZE = 2000


# --------------------------------------------------
# 2. CONNECTION FUNCTIONS
# --------------------------------------------------

def get_local_connection():
    return pymysql.connect(
        host=os.environ["LOCAL_HOST"],
        port=int(os.getenv("LOCAL_PORT", 3306)),
        user=os.environ["LOCAL_USER"],
        password=os.environ["LOCAL_PASSWORD"],
        database=os.environ["LOCAL_DATABASE"],
        charset="utf8mb4",
        cursorclass=SSCursor,
        autocommit=False,
    )


def get_tidb_connection():
    ca_path = PROJECT_ROOT / os.environ["TIDB_SSL_CA"]

    if not ca_path.is_file():
        raise FileNotFoundError(
            f"TiDB CA certificate not found: {ca_path}"
        )

    ssl_context = ssl.create_default_context(
        cafile=str(ca_path)
    )

    return pymysql.connect(
        host=os.environ["TIDB_HOST"],
        port=int(os.getenv("TIDB_PORT", 4000)),
        user=os.environ["TIDB_USER"],
        password=os.environ["TIDB_PASSWORD"],
        database=os.environ["TIDB_DATABASE"],
        charset="utf8mb4",
        ssl=ssl_context,
        autocommit=False,
    )


# --------------------------------------------------
# 3. VALIDATE SOURCE TABLES AND DESTINATION
# --------------------------------------------------

def validate_source(source):
    with source.cursor() as cursor:
        cursor.execute("SHOW TABLES")
        available = {row[0] for row in cursor.fetchall()}

    missing = set(TABLES) - available

    if missing:
        raise RuntimeError(
            f"Missing source tables: {sorted(missing)}"
        )

    print("Source database: all 11 tables found.")


def validate_destination(destination):
    with destination.cursor() as cursor:
        cursor.execute("SHOW TABLES")
        existing = {row[0] for row in cursor.fetchall()}

    unexpected = existing - set(TABLES)

    if unexpected:
        raise RuntimeError(
            f"Unexpected destination tables: {sorted(unexpected)}"
        )

    for table in TABLES:
        if table in existing:
            with destination.cursor() as cursor:
                cursor.execute(f"SELECT COUNT(*) FROM `{table}`")
                count = cursor.fetchone()[0]

            if count != 0:
                raise RuntimeError(
                    f"Destination table '{table}' already "
                    f"contains {count} rows. Migration stopped "
                    "to prevent accidental duplication."
                )

    print("Destination database: empty and ready.")


# --------------------------------------------------
# 4. CREATE DESTINATION TABLE STRUCTURES
# --------------------------------------------------

def create_destination_tables(source, destination):
    print("\nCreating destination table structures...")

    for table in TABLES:
        with source.cursor() as source_cursor:
            source_cursor.execute(
                f"SHOW CREATE TABLE `{table}`"
            )
            create_statement = source_cursor.fetchone()[1]

        with destination.cursor() as destination_cursor:
            destination_cursor.execute(create_statement)

        destination.commit()
        print(f"Created: {table}")

    print("All destination table structures created.")


# --------------------------------------------------
# 5. TRANSFER DATA IN BATCHES
# --------------------------------------------------

def migrate_table(source, destination, table):
    print(f"\nMigrating table: {table}")

    with source.cursor() as source_cursor:
        source_cursor.execute(f"SELECT * FROM `{table}`")

        columns = [
            description[0]
            for description in source_cursor.description
        ]

        placeholders = ", ".join(["%s"] * len(columns))
        column_names = ", ".join(
            f"`{column}`" for column in columns
        )

        insert_sql = (
            f"INSERT INTO `{table}` "
            f"({column_names}) VALUES ({placeholders})"
        )

        transferred = 0

        with destination.cursor() as destination_cursor:
            while True:
                batch = source_cursor.fetchmany(BATCH_SIZE)

                if not batch:
                    break

                destination_cursor.executemany(
                    insert_sql,
                    batch
                )

                destination.commit()
                transferred += len(batch)

                print(
                    f"  Transferred: {transferred:,} rows",
                    end="\r"
                )

    print(f"\nCompleted {table}: {transferred:,} rows")

    return transferred


# --------------------------------------------------
# 6. VERIFY DESTINATION ROW COUNTS
# --------------------------------------------------

def validate_migration(source, destination):
    print("\nFINAL ROW COUNT VALIDATION")
    print("-" * 55)

    all_valid = True
    total_rows = 0

    for table in TABLES:
        with source.cursor() as cursor:
            cursor.execute(f"SELECT COUNT(*) FROM `{table}`")
            source_count = cursor.fetchone()[0]

        with destination.cursor() as cursor:
            cursor.execute(f"SELECT COUNT(*) FROM `{table}`")
            destination_count = cursor.fetchone()[0]

        match = source_count == destination_count

        if not match:
            all_valid = False

        total_rows += destination_count

        status = "PASS" if match else "FAIL"

        print(
            f"{table:<27} "
            f"{source_count:>10,} "
            f"{destination_count:>12,} "
            f"{status}"
        )

    print("-" * 55)
    print(f"Total destination rows: {total_rows:,}")

    if not all_valid:
        raise RuntimeError(
            "Migration validation failed. "
            "Check the table counts above."
        )

    print("\nSUCCESS: All table row counts match.")


# --------------------------------------------------
# 7. MAIN EXECUTION
# --------------------------------------------------

def main():
    source = None
    destination = None

    try:
        print("Connecting to local MySQL...")
        source = get_local_connection()
        print("Local MySQL connection successful.")

        print("\nConnecting to TiDB Cloud...")
        destination = get_tidb_connection()
        print("TiDB Cloud connection successful.")

        validate_source(source)
        validate_destination(destination)

        test_connections(source, destination)

        create_destination_tables(source, destination)

        print("\nStarting data migration...")

        for table in TABLES:
            migrate_table(source, destination, table)

        validate_migration(source, destination)

    except Exception as error:
        if destination:
            destination.rollback()

        print(f"\nMIGRATION ERROR: {error}")
        sys.exit(1)

    finally:
        if source:
            source.close()

        if destination:
            destination.close()

    print("\nMigration process finished.")

def test_connections(source, destination):
    print("\nTesting database connections...")

    with source.cursor() as cursor:
        cursor.execute("SELECT DATABASE(), VERSION()")
        print("Local MySQL:", cursor.fetchone())

    with destination.cursor() as cursor:
        cursor.execute("SELECT DATABASE(), VERSION()")
        print("TiDB Cloud:", cursor.fetchone())

    print("\nBoth database connections are working.")


if __name__ == "__main__":
    main()
   
