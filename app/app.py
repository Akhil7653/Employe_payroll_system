from flask import Flask, render_template, request, redirect, url_for, flash, jsonify
import mysql.connector

app = Flask(__name__)
app.secret_key = "payrollsecret"  # for flash messages

# =============================
# Database connection
# =============================
def get_db_connection():
    return mysql.connector.connect(
        host="localhost",
        user="root",
        password="Akhil@1805",
        database="payroll_system"
    )


# =============================
# Home Page
# =============================
@app.route('/')
def home():
    return render_template('index.html')


# =============================
# Add Employee Page
# =============================
@app.route('/add', methods=['GET', 'POST'])
def add_employee():
    conn = get_db_connection()
    cur = conn.cursor(dictionary=True)
    cur.execute("SELECT dept_id, dept_name FROM departments")
    departments = cur.fetchall()

    if request.method == 'POST':
        data = (
            request.form['first_name'],
            request.form['last_name'],
            request.form['email'],
            request.form['phone'],
            request.form['hire_date'],
            request.form['job_title'],
            request.form['dept_id'],
            request.form['basic_salary']
        )
        cur.callproc('add_employee', data)
        conn.commit()
        flash('✅ Employee added successfully!')
        return redirect(url_for('add_employee'))

    cur.close()
    conn.close()
    return render_template('add_employee.html', departments=departments)


# =============================
# Generate Payroll (Dynamic + Result Display)
# =============================
@app.route('/payroll', methods=['GET', 'POST'])
def generate_payroll():
    conn = get_db_connection()
    cur = conn.cursor(dictionary=True)

    # Fetch all departments for dropdown
    cur.execute("SELECT dept_id, dept_name FROM departments")
    departments = cur.fetchall()

    payroll_result = None  # To store result from procedure

    if request.method == 'POST':
        emp_id = request.form['emp_id']
        pay_month = request.form['pay_month']
        allowance = request.form['allowance']
        deduction = request.form['deduction']

        # Call stored procedure
        cur.callproc('generate_payroll', (emp_id, pay_month, allowance, deduction))

        # ✅ Fetch the returned payroll record
        for result in cur.stored_results():
            payroll_result = result.fetchone()

        conn.commit()
        flash('✅ Payroll generated successfully!')

    cur.close()
    conn.close()
    return render_template('generate_payroll.html', departments=departments, payroll_result=payroll_result)


# =============================
# Fetch employees dynamically by department (AJAX)
# =============================
@app.route('/get_employees/<int:dept_id>')
def get_employees(dept_id):
    conn = get_db_connection()
    cur = conn.cursor(dictionary=True)
    cur.execute("SELECT emp_id, CONCAT(first_name, ' ', last_name) AS full_name FROM employees WHERE dept_id = %s", (dept_id,))
    employees = cur.fetchall()
    cur.close()
    conn.close()
    return jsonify(employees)


# =============================
# Search Employee
# =============================
@app.route('/search', methods=['GET', 'POST'])
def search_employee():
    results = []
    if request.method == 'POST':
        name = request.form['name']
        conn = get_db_connection()
        cur = conn.cursor()
        cur.callproc('search_employee', (name,))
        for result in cur.stored_results():
            results = result.fetchall()
        cur.close()
        conn.close()
    return render_template('search.html', results=results)


# =============================
# Run App
# =============================
if __name__ == "__main__":
    app.run(debug=True)
