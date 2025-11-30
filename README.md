# Recipe API

A full-featured FastAPI application for managing recipes with user authentication, authorization, and password reset functionality.

## Features

- User registration and authentication with JWT tokens
- Password reset functionality with secure tokens
- Complete CRUD operations for recipes
- User-specific recipe management
- PostgreSQL database
- Docker containerization
- Interactive API documentation (Swagger UI)

## Tech Stack

- FastAPI
- PostgreSQL
- SQLAlchemy ORM
- Pydantic for data validation
- JWT for authentication
- Docker & Docker Compose
- Bcrypt for password hashing

## Project Structure

```
fast-api/
├── app/
│   ├── __init__.py
│   ├── main.py              # FastAPI application entry point
│   ├── config.py            # Configuration settings
│   ├── database.py          # Database connection setup
│   ├── models.py            # SQLAlchemy models
│   ├── schemas.py           # Pydantic schemas
│   ├── auth.py              # Authentication utilities
│   └── routers/
│       ├── __init__.py
│       ├── auth.py          # Authentication endpoints
│       └── recipes.py       # Recipe CRUD endpoints
├── .env                     # Environment variables (not in git)
├── .env.example            # Example environment variables
├── requirements.txt         # Python dependencies
├── Dockerfile              # Docker configuration
└── docker-compose.yml      # Docker Compose configuration
```

## Getting Started

### Prerequisites

- Docker and Docker Compose installed on your system

### Installation & Running

1. Clone the repository:
```bash
git clone <repository-url>
cd fast-api
```

2. Copy the example environment file:
```bash
cp .env.example .env
```

3. Build and run the application with Docker Compose:
```bash
docker-compose up --build
```

The application will be available at:
- API: http://localhost:8000
- Interactive API docs (Swagger): http://localhost:8000/docs
- Alternative API docs (ReDoc): http://localhost:8000/redoc

### Making Code Changes

The application uses volume mounts so your code changes are immediately synced to the container.

**Option 1: Auto-reload (Recommended for development)**
```bash
./watch.sh
```
This watches for file changes and automatically reloads. Press `Ctrl+C` to stop.

For faster detection, install fswatch:
```bash
brew install fswatch
```

**Option 2: Manual reload**
```bash
./reload.sh
```

Or manually:
```bash
docker-compose restart web
```

**For dependency changes** (requirements.txt), rebuild the image:
```bash
docker-compose up --build
```

### Stopping the Application

```bash
docker-compose down
```

To remove the database volume as well:
```bash
docker-compose down -v
```

## API Endpoints

### Authentication Endpoints

| Method | Endpoint | Description | Authentication Required |
|--------|----------|-------------|------------------------|
| POST | `/auth/register` | Register a new user | No |
| POST | `/auth/login` | Login and get access token | No |
| POST | `/auth/logout` | Logout (invalidate token client-side) | Yes |
| GET | `/auth/me` | Get current user info | Yes |
| POST | `/auth/password-reset-request` | Request password reset token | No |
| POST | `/auth/password-reset` | Reset password with token | No |

### Recipe Endpoints

| Method | Endpoint | Description | Authentication Required |
|--------|----------|-------------|------------------------|
| POST | `/recipes/` | Create a new recipe | Yes |
| GET | `/recipes/` | Get all recipes (with pagination) | No |
| GET | `/recipes/my-recipes` | Get current user's recipes | Yes |
| GET | `/recipes/{recipe_id}` | Get a specific recipe | No |
| PUT | `/recipes/{recipe_id}` | Update a recipe (owner only) | Yes |
| DELETE | `/recipes/{recipe_id}` | Delete a recipe (owner only) | Yes |

### Other Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/` | Root endpoint with API info |
| GET | `/health` | Health check endpoint |

## Authentication

This API uses JWT (JSON Web Tokens) for authentication.

### How to Authenticate

1. Register a new user or login with existing credentials
2. You'll receive an access token
3. Include the token in subsequent requests in the Authorization header:
   ```
   Authorization: Bearer <your_access_token>
   ```

### Token Expiration

- Access tokens expire after 30 minutes (configurable in .env)
- Password reset tokens expire after 15 minutes (configurable in .env)

## API Usage Examples

### Register a New User

```bash
curl -X POST "http://localhost:8000/auth/register" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "username": "johndoe",
    "password": "securepassword123"
  }'
```

### Login

```bash
curl -X POST "http://localhost:8000/auth/login" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=johndoe&password=securepassword123"
```

Response:
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "token_type": "bearer"
}
```

### Create a Recipe

```bash
curl -X POST "http://localhost:8000/recipes/" \
  -H "Authorization: Bearer <your_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Chocolate Chip Cookies",
    "description": "Classic homemade chocolate chip cookies",
    "ingredients": "2 cups flour, 1 cup butter, 1 cup sugar, 2 eggs, 2 cups chocolate chips",
    "instructions": "1. Preheat oven to 350F. 2. Mix ingredients. 3. Bake for 12 minutes.",
    "prep_time": 15,
    "cook_time": 12,
    "servings": 24
  }'
```

### Get All Recipes

```bash
curl -X GET "http://localhost:8000/recipes/"
```

### Get a Specific Recipe

```bash
curl -X GET "http://localhost:8000/recipes/1"
```

### Update a Recipe

```bash
curl -X PUT "http://localhost:8000/recipes/1" \
  -H "Authorization: Bearer <your_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Updated Recipe Title",
    "prep_time": 20
  }'
```

### Delete a Recipe

```bash
curl -X DELETE "http://localhost:8000/recipes/1" \
  -H "Authorization: Bearer <your_token>"
```

### Request Password Reset

```bash
curl -X POST "http://localhost:8000/auth/password-reset-request" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com"
  }'
```

Response will include the reset token (in production, this would be sent via email):
```json
{
  "message": "If the email exists, a password reset token has been generated",
  "reset_token": "abc123xyz..."
}
```

### Reset Password

```bash
curl -X POST "http://localhost:8000/auth/password-reset" \
  -H "Content-Type: application/json" \
  -d '{
    "token": "abc123xyz...",
    "new_password": "newSecurePassword456"
  }'
```

## Database Schema

### Users Table
- id (Primary Key)
- email (Unique)
- username (Unique)
- hashed_password
- is_active
- created_at

### Recipes Table
- id (Primary Key)
- title
- description
- ingredients
- instructions
- prep_time
- cook_time
- servings
- owner_id (Foreign Key to Users)
- created_at
- updated_at

### Password Reset Tokens Table
- id (Primary Key)
- token (Unique)
- user_id (Foreign Key to Users)
- expires_at
- used
- created_at

## Development

### Running Without Docker

If you prefer to run the application without Docker:

1. Create a virtual environment:
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

2. Install dependencies:
```bash
pip install -r requirements.txt
```

3. Set up a PostgreSQL database and update the DATABASE_URL in .env

4. Run the application:
```bash
uvicorn app.main:app --reload
```

## Security Notes

- The SECRET_KEY in .env should be changed in production
- In production, password reset tokens should be sent via email, not returned in the API response
- HTTPS should be used in production
- Consider implementing rate limiting for authentication endpoints
- The CORS middleware is currently configured to allow all origins (*)

## License

MIT
