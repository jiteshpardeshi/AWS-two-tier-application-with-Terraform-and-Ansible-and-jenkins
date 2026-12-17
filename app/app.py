import os
import pymysql

from flask import Flask, render_template, request, redirect, url_for

app = Flask(__name__)

DB_HOST = os.getenv("DB_HOST", "10.0.2.65")
DB_USER = os.getenv("DB_USER", "studentuser")
DB_PASSWORD = os.getenv("DB_PASSWORD")
DB_NAME = os.getenv("DB_NAME", "studentdb")


def get_db_connection():
    return pymysql.connect(
        host=DB_HOST,
        user=DB_USER,
        password=DB_PASSWORD,
        database=DB_NAME,
        cursorclass=pymysql.cursors.DictCursor
    )


@app.route("/")
def index():
    try:
        connection = get_db_connection()

        with connection.cursor() as cursor:
            cursor.execute("SELECT * FROM students ORDER BY id DESC")
            students = cursor.fetchall()

        connection.close()

        return render_template("index.html", students=students)

    except Exception as error:
        return f"Database connection failed: {error}", 500


@app.route("/add", methods=["POST"])
def add_student():
    name = request.form.get("name", "").strip()
    email = request.form.get("email", "").strip()
    course = request.form.get("course", "").strip()

    if not name or not email or not course:
        return "All fields are required", 400

    try:
        connection = get_db_connection()

        with connection.cursor() as cursor:
            sql = """
                INSERT INTO students (name, email, course)
                VALUES (%s, %s, %s)
            """
            cursor.execute(sql, (name, email, course))

        connection.commit()
        connection.close()

        return redirect(url_for("index"))

    except Exception as error:
        return f"Unable to add student: {error}", 500


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000)
