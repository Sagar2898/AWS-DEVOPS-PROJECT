
import os
import psycopg2
from psycopg2.extras import RealDictCursor
from flask import Flask, jsonify, request
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)


def get_db_connection():
    return psycopg2.connect(
        host=os.getenv("DB_HOST"),
        port=os.getenv("DB_PORT"),
        database=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        cursor_factory=RealDictCursor
    )


@app.route("/")
def home():
    return jsonify({
        "message": "Employee Management Application is running"
    })


@app.route("/health")
def health():
    return jsonify({"status": "UP"})


# READ: Get all employees
@app.route("/employees", methods=["GET"])
def get_employees():
    try:
        with get_db_connection() as conn:
            with conn.cursor() as cursor:
                cursor.execute(
                    "SELECT * FROM employees ORDER BY id"
                )
                employees = cursor.fetchall()

        return jsonify(employees), 200

    except Exception:
        app.logger.exception("Failed to retrieve employees")
        return jsonify({"error": "Database operation failed"}), 500


# CREATE: Add a new employee
@app.route("/employees", methods=["POST"])
def add_employee():
    data = request.get_json(silent=True) or {}

    name = data.get("name")
    email = data.get("email")
    department = data.get("department")
    salary = data.get("salary")

    if not name or not email:
        return jsonify({
            "error": "Name and email are required"
        }), 400

    try:
        with get_db_connection() as conn:
            with conn.cursor() as cursor:
                cursor.execute(
                    """
                    INSERT INTO employees
                    (name, email, department, salary)
                    VALUES (%s, %s, %s, %s)
                    RETURNING *
                    """,
                    (name, email, department, salary)
                )
                employee = cursor.fetchone()

        return jsonify({
            "message": "Employee created successfully",
            "employee": employee
        }), 201

    except psycopg2.errors.UniqueViolation:
        return jsonify({
            "error": "Employee email already exists"
        }), 409

    except Exception:
        app.logger.exception("Failed to create employee")
        return jsonify({"error": "Database operation failed"}), 500


# UPDATE: Update an employee
@app.route("/employees/<int:employee_id>", methods=["PUT"])
def update_employee(employee_id):
    data = request.get_json(silent=True) or {}

    name = data.get("name")
    email = data.get("email")
    department = data.get("department")
    salary = data.get("salary")

    if not name or not email:
        return jsonify({
            "error": "Name and email are required"
        }), 400

    try:
        with get_db_connection() as conn:
            with conn.cursor() as cursor:
                cursor.execute(
                    """
                    UPDATE employees
                    SET name = %s,
                        email = %s,
                        department = %s,
                        salary = %s
                    WHERE id = %s
                    RETURNING *
                    """,
                    (name, email, department, salary, employee_id)
                )
                employee = cursor.fetchone()

        if employee is None:
            return jsonify({"error": "Employee not found"}), 404

        return jsonify({
            "message": "Employee updated successfully",
            "employee": employee
        }), 200

    except psycopg2.errors.UniqueViolation:
        return jsonify({
            "error": "Employee email already exists"
        }), 409

    except Exception:
        app.logger.exception("Failed to update employee")
        return jsonify({"error": "Database operation failed"}), 500


# DELETE: Delete an employee
@app.route("/employees/<int:employee_id>", methods=["DELETE"])
def delete_employee(employee_id):
    try:
        with get_db_connection() as conn:
            with conn.cursor() as cursor:
                cursor.execute(
                    """
                    DELETE FROM employees
                    WHERE id = %s
                    RETURNING id
                    """,
                    (employee_id,)
                )
                deleted_employee = cursor.fetchone()

        if deleted_employee is None:
            return jsonify({"error": "Employee not found"}), 404

        return jsonify({
            "message": "Employee deleted successfully"
        }), 200

    except Exception:
        app.logger.exception("Failed to delete employee")
        return jsonify({"error": "Database operation failed"}), 500


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)


import os
import psycopg2
from psycopg2.extras import RealDictCursor
from flask import Flask, jsonify
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)

def get_db_connection():
    return psycopg2.connect(
        host=os.getenv("DB_HOST"),
        port=os.getenv("DB_PORT"),
        database=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        cursor_factory=RealDictCursor
    )

@app.route("/")
def home():
    return jsonify({
        "message": "Employee Management Application is running"
    })

@app.route("/health")
def health():
    return jsonify({"status": "UP"})

@app.route("/employees")
def get_employees():
    try:
        connection = get_db_connection()
        cursor = connection.cursor()

        cursor.execute("SELECT * FROM employees ORDER BY id")

        employees = cursor.fetchall()

        cursor.close()
        connection.close()

        return jsonify(employees)

    except Exception as error:
        return jsonify({"error": str(error)}), 500

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
from flask import Flask, jsonify

app = Flask(__name__)

@app.route("/")
def home():
    return jsonify({
        "message": "Welcome to Employee Management Application",
        "status": "Application is running successfully"
    })

@app.route("/health")
def health():
    return jsonify({
        "status": "UP"
    })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
