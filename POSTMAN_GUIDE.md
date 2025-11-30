# Postman API Testing Guide

This guide will help you test the Recipe API using Postman.

## Prerequisites

- Postman installed on your computer (download from https://www.postman.com/downloads/)
- Recipe API running locally (via Docker Compose)

## Importing the Collection

1. Open Postman
2. Click "Import" button in the top left
3. Select the `Recipe_API.postman_collection.json` file from this project
4. The collection will be imported with all endpoints configured

## Collection Variables

The collection uses variables to make testing easier:

- `baseUrl`: Default is `http://localhost:8000` (API base URL)
- `token`: Automatically populated after login (JWT access token)
- `resetToken`: Automatically populated after password reset request

You can view/edit these variables by clicking on the collection name and selecting the "Variables" tab.

## Testing Workflow

### 1. Register a New User

**Endpoint:** `POST /auth/register`

1. Navigate to "Authentication" > "Register User"
2. Review the request body (you can modify the email, username, and password)
3. Click "Send"
4. Expected response: 201 Created with user details

**Example Request Body:**
```json
{
  "email": "john.doe@example.com",
  "username": "johndoe",
  "password": "password123"
}
```

**Example Response:**
```json
{
  "id": 1,
  "email": "john.doe@example.com",
  "username": "johndoe",
  "is_active": true,
  "created_at": "2024-01-15T10:30:00"
}
```

### 2. Login

**Endpoint:** `POST /auth/login`

1. Navigate to "Authentication" > "Login"
2. The request uses form-data with username and password
3. Click "Send"
4. The access token will be automatically saved to the `token` variable
5. Expected response: 200 OK with access token

**Example Response:**
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "token_type": "bearer"
}
```

### 3. Get Current User Info

**Endpoint:** `GET /auth/me`

1. Navigate to "Authentication" > "Get Current User"
2. The Authorization header will automatically use the saved token
3. Click "Send"
4. Expected response: 200 OK with user details

### 4. Create a Recipe

**Endpoint:** `POST /recipes/`

1. Navigate to "Recipes" > "Create Recipe"
2. Review the request body (you can modify the recipe details)
3. Click "Send"
4. Expected response: 201 Created with recipe details

**Example Request Body:**
```json
{
  "title": "Chocolate Chip Cookies",
  "description": "Classic homemade chocolate chip cookies",
  "ingredients": "2 cups flour, 1 cup butter, 1 cup sugar, 2 eggs, 2 cups chocolate chips",
  "instructions": "1. Preheat oven to 350°F. 2. Mix ingredients. 3. Bake for 12 minutes.",
  "prep_time": 15,
  "cook_time": 12,
  "servings": 24
}
```

### 5. Get All Recipes

**Endpoint:** `GET /recipes/`

1. Navigate to "Recipes" > "Get All Recipes"
2. Note the query parameters for pagination (skip and limit)
3. Click "Send"
4. Expected response: 200 OK with array of recipes

### 6. Get My Recipes

**Endpoint:** `GET /recipes/my-recipes`

1. Navigate to "Recipes" > "Get My Recipes"
2. This returns only recipes created by the authenticated user
3. Click "Send"
4. Expected response: 200 OK with array of user's recipes

### 7. Get Recipe by ID

**Endpoint:** `GET /recipes/{recipe_id}`

1. Navigate to "Recipes" > "Get Recipe by ID"
2. Update the recipe ID in the URL (e.g., change `/recipes/1` to `/recipes/2`)
3. Click "Send"
4. Expected response: 200 OK with recipe details including owner information

### 8. Update a Recipe

**Endpoint:** `PUT /recipes/{recipe_id}`

1. Navigate to "Recipes" > "Update Recipe"
2. Update the recipe ID in the URL
3. Modify the request body with fields you want to update (you don't need to include all fields)
4. Click "Send"
5. Expected response: 200 OK with updated recipe details

**Note:** You can only update recipes you own. If you try to update someone else's recipe, you'll get a 403 Forbidden error.

**Example Request Body (partial update):**
```json
{
  "title": "Updated Recipe Title",
  "prep_time": 20
}
```

### 9. Delete a Recipe

**Endpoint:** `DELETE /recipes/{recipe_id}`

1. Navigate to "Recipes" > "Delete Recipe"
2. Update the recipe ID in the URL
3. Click "Send"
4. Expected response: 204 No Content

**Note:** You can only delete recipes you own.

### 10. Password Reset Flow

#### Step 1: Request Password Reset

**Endpoint:** `POST /auth/password-reset-request`

1. Navigate to "Authentication" > "Request Password Reset"
2. Provide the email address
3. Click "Send"
4. The reset token will be automatically saved to the `resetToken` variable
5. Expected response: 200 OK with message and reset token

**Example Request Body:**
```json
{
  "email": "john.doe@example.com"
}
```

**Note:** In production, the reset token would be sent via email instead of being returned in the response.

#### Step 2: Reset Password

**Endpoint:** `POST /auth/password-reset`

1. Navigate to "Authentication" > "Reset Password"
2. The request will automatically use the saved `resetToken` variable
3. Modify the new password if desired
4. Click "Send"
5. Expected response: 200 OK with success message

**Example Request Body:**
```json
{
  "token": "{{resetToken}}",
  "new_password": "newPassword123"
}
```

### 11. Logout

**Endpoint:** `POST /auth/logout`

1. Navigate to "Authentication" > "Logout"
2. Click "Send"
3. Expected response: 200 OK with logout message

**Note:** After logout, you should manually clear the token from the collection variables or obtain a new one by logging in again.

## Testing Authentication

### Testing Protected Endpoints Without Token

To test authentication:

1. Go to any protected endpoint (e.g., "Create Recipe")
2. Remove or modify the Authorization header
3. Click "Send"
4. Expected response: 401 Unauthorized

### Testing with Expired Token

Tokens expire after 30 minutes by default. If you get a 401 error on a protected endpoint:

1. Go back to the "Login" endpoint
2. Click "Send" to get a fresh token
3. Try the protected endpoint again

## Testing Authorization

### Testing Recipe Update/Delete by Non-Owner

1. Register and login as User A
2. Create a recipe (note the recipe ID)
3. Logout or register and login as User B
4. Try to update or delete the recipe created by User A
5. Expected response: 403 Forbidden

## Common HTTP Status Codes

- `200 OK`: Request successful
- `201 Created`: Resource created successfully
- `204 No Content`: Resource deleted successfully
- `400 Bad Request`: Invalid request data
- `401 Unauthorized`: Missing or invalid authentication token
- `403 Forbidden`: Authenticated but not authorized to perform the action
- `404 Not Found`: Resource not found
- `422 Unprocessable Entity`: Validation error

## Running Test Scripts

Each request in the collection includes test scripts that automatically verify the response. After sending a request:

1. Click on the "Test Results" tab
2. You'll see which tests passed or failed
3. Green checkmarks indicate passed tests
4. Red X marks indicate failed tests

## Tips for Testing

1. **Use the collection variables**: The collection is set up to automatically save tokens, making it easier to test authenticated endpoints
2. **Test in sequence**: Follow the workflow order for the best experience
3. **Check the console**: Use Postman's console (View > Show Postman Console) to see detailed request/response information
4. **Save responses**: You can save example responses for each endpoint by clicking "Save Response" after sending a request
5. **Use environments**: Create different environments (development, staging, production) by creating Postman environments and changing the `baseUrl` variable

## Troubleshooting

### Connection Refused Error

If you get a connection error:
- Ensure Docker containers are running: `docker-compose ps`
- Check that the API is accessible: `curl http://localhost:8000/health`
- Verify the `baseUrl` variable is set correctly

### 401 Unauthorized on Protected Endpoints

- Ensure you've logged in and the token is saved
- Check that the Authorization header is present
- Verify the token hasn't expired (tokens expire after 30 minutes)

### 422 Validation Error

- Check the request body format matches the expected schema
- Ensure all required fields are provided
- Verify field types and constraints (e.g., email format, password length)

### 404 Not Found

- Verify the recipe ID exists
- Check the URL path is correct
- Ensure you're using the correct HTTP method

## Additional Resources

- FastAPI Interactive Docs: http://localhost:8000/docs
- FastAPI Alternative Docs: http://localhost:8000/redoc
- API Health Check: http://localhost:8000/health
