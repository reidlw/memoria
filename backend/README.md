# Memoria Backend Service

Python FastAPI service for analyzing photos with Claude AI.

## Setup

1. **Install uv (if not already installed):**
   ```bash
   curl -LsSf https://astral.sh/uv/install.sh | sh
   ```

2. **Navigate to backend directory:**
   ```bash
   cd backend
   ```

3. **Install dependencies with uv:**
   ```bash
   uv venv
   source .venv/bin/activate  # On Windows: .venv\Scripts\activate
   uv pip install -r requirements.txt
   ```

4. **Set your API key (optional):**
   ```bash
   export ANTHROPIC_API_KEY="your-api-key-here"
   ```

   Or configure it via the API after starting the service.

## Running the Service

```bash
uv run main.py
```

Or activate the venv first:
```bash
source .venv/bin/activate
python main.py
```

The service will start at `http://localhost:8000`

## API Endpoints

### Health Check
```bash
GET /
```

### Configure API Key
```bash
POST /configure
{
  "api_key": "sk-ant-..."
}
```

### Analyze Image (Base64)
```bash
POST /analyze
{
  "image_base64": "base64-encoded-image-data",
  "model": "claude-3-5-sonnet-20241022",
  "max_tokens": 500
}
```

### Analyze Image (File Upload)
```bash
POST /analyze/upload
Content-Type: multipart/form-data
- file: image file
- model: (optional) "claude-3-5-sonnet-20241022"
- max_tokens: (optional) 500
```

## API Documentation

Interactive API docs available at:
- Swagger UI: `http://localhost:8000/docs`
- ReDoc: `http://localhost:8000/redoc`

## Development

The service uses:
- **FastAPI** for the web framework
- **Anthropic SDK** for Claude API integration
- **Uvicorn** as the ASGI server

## Testing

Test the service with curl:

```bash
# Health check
curl http://localhost:8000/

# Configure API key
curl -X POST http://localhost:8000/configure \
  -H "Content-Type: application/json" \
  -d '{"api_key":"your-key-here"}'

# Analyze an image
curl -X POST http://localhost:8000/analyze/upload \
  -F "file=@path/to/image.jpg"
```
