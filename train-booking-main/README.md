# Train Booking System

A web-based train booking system built with Flask that allows users to search for train routes, find shortest paths using Dijkstra's algorithm, and book tickets.

## Features

- **User Authentication**: Register and login functionality
- **Route Finding**: Find shortest routes between stations using Dijkstra's algorithm
- **Optimization Options**: Optimize routes by distance or travel time
- **Train Search**: View available trains for selected routes
- **Ticket Booking**: Book tickets with passenger details
- **My Tickets**: View all booked tickets
- **Modern UI**: Beautiful and responsive user interface

## Prerequisites

- Python 3.7 or higher
- MySQL 5.7 or higher
- pip (Python package manager)

## Installation

1. **Clone the repository** (or navigate to the project directory):
   ```bash
   cd train-booking-main
   ```

2. **Create a virtual environment** (recommended):
   ```bash
   python -m venv venv
   ```

3. **Activate the virtual environment**:
   - On Windows:
     ```bash
     venv\Scripts\activate
     ```
   - On Linux/Mac:
     ```bash
     source venv/bin/activate
     ```

4. **Install dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

5. **Set up MySQL database**:
   - Make sure MySQL is running on your system
   - Open MySQL command line or MySQL Workbench
   - Run the database schema file:
     ```bash
     mysql -u root -p < database_schema.sql
     ```
   - Or import `database_schema.sql` using MySQL Workbench

6. **Configure database connection**:
   
   **Option 1: Using environment variables (Recommended)**:
   ```bash
   # On Windows (PowerShell)
   $env:MYSQL_PASSWORD='your_password'
   $env:MYSQL_USER='root'
   $env:MYSQL_DB='train'
   
   # On Linux/Mac
   export MYSQL_PASSWORD='your_password'
   export MYSQL_USER='root'
   export MYSQL_DB='train'
   ```
   
   **Option 2: Direct configuration in app.py**:
   - Open `app.py`
   - Update the MySQL configuration (lines 12-15):
     ```python
     app.config['MYSQL_PASSWORD'] = os.environ.get('MYSQL_PASSWORD', 'your_password')
     ```
   - Replace `'your_password'` with your MySQL root password
   
   **Note**: The default password in app.py is set to 'Cobrakai@123'. Make sure to change it to your MySQL password either via environment variable or by modifying app.py directly.

## Running the Application

1. **Start the Flask application**:
   ```bash
   python app.py
   ```

2. **Open your web browser** and navigate to:
   ```
   http://localhost:5000
   ```

3. **Register a new account** or login with existing credentials

## Project Structure

```
train-booking-main/
│
├── app.py                 # Main Flask application
├── database_schema.sql    # Database schema and sample data
├── requirements.txt       # Python dependencies
├── README.md             # This file
│
├── templates/            # HTML templates
│   ├── login.html
│   ├── register.html
│   ├── dashboard.html
│   ├── route_results.html
│   └── my_tickets.html
│
└── static/              # CSS files
    ├── login.css
    ├── register.css
    └── dashboard.css
```

## Database Schema

The database includes the following tables:

- **users**: User accounts and authentication
- **stations**: Railway stations
- **station_connections**: Connections between stations (for route finding)
- **trains**: Train information
- **train_routes**: Train routes and schedules
- **tickets**: Booked tickets

## Usage

1. **Register/Login**: Create an account or login with existing credentials

2. **Search for Routes**:
   - Select source and destination stations
   - Choose optimization metric (distance or time)
   - Click "Find Route"

3. **View Results**:
   - See the shortest route between stations
   - View available trains for the route
   - See train details, timings, and fares

4. **Book Tickets**:
   - Select a train from the results
   - Enter passenger name and journey date
   - Click "Book Ticket"

5. **View Tickets**:
   - Click "My Tickets" to see all booked tickets
   - View ticket details including seat number and fare

## Algorithm

The system uses **Dijkstra's algorithm** to find the shortest path between two stations. The algorithm can optimize for:
- **Distance**: Shortest route by kilometers
- **Time**: Fastest route by travel time

## Notes

- The database includes sample data for testing
- Make sure MySQL is running before starting the application
- Update the MySQL password in `app.py` before running
- The application runs in debug mode by default (change for production)

## Troubleshooting

1. **MySQL Connection Error**:
   - Ensure MySQL is running
   - Check MySQL username and password in `app.py`
   - Verify the database 'train' exists

2. **Module Not Found Error**:
   - Make sure all dependencies are installed: `pip install -r requirements.txt`
   - On Windows, you may need to install MySQL client separately

3. **Database Error**:
   - Make sure the database schema is imported correctly
   - Check that all tables are created

## License

This project is open source and available for educational purposes.

## Author

Train Booking System - Flask Application
