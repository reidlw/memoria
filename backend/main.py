"""
Memoria Backend Service
FastAPI service for analyzing photos with Claude AI
"""

from fastapi import FastAPI, HTTPException, File, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import anthropic
import base64
import os
from typing import Optional
import uvicorn

app = FastAPI(title="Memoria Analysis Service", version="1.0.0")

# Enable CORS for local development
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, restrict to your app
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Global client (will be configured with API key)
client: Optional[anthropic.Anthropic] = None


class AnalysisRequest(BaseModel):
    """Request model for image analysis"""
    image_base64: str
    model: str = "claude-3-5-sonnet-20241022"
    max_tokens: int = 500


class AnalysisResponse(BaseModel):
    """Response model for image analysis"""
    description: str
    model_used: str
    tokens_used: Optional[int] = None


class ConfigRequest(BaseModel):
    """Request to configure API key"""
    api_key: str


@app.get("/")
async def root():
    """Health check endpoint"""
    return {
        "service": "Memoria Analysis Service",
        "status": "running",
        "api_configured": client is not None
    }


@app.post("/configure")
async def configure(config: ConfigRequest):
    """Configure the Anthropic API key"""
    global client
    try:
        client = anthropic.Anthropic(api_key=config.api_key)
        # Test the key with a simple request
        return {"status": "configured", "api_key_valid": True}
    except Exception as e:
        raise HTTPException(status_code=400, detail=f"Invalid API key: {str(e)}")


@app.post("/analyze", response_model=AnalysisResponse)
async def analyze_image(request: AnalysisRequest):
    """Analyze an image and return a description"""
    if client is None:
        raise HTTPException(
            status_code=503,
            detail="API key not configured. Call /configure first."
        )

    try:
        # Create message with vision
        message = client.messages.create(
            model=request.model,
            max_tokens=request.max_tokens,
            messages=[
                {
                    "role": "user",
                    "content": [
                        {
                            "type": "image",
                            "source": {
                                "type": "base64",
                                "media_type": "image/jpeg",
                                "data": request.image_base64,
                            },
                        },
                        {
                            "type": "text",
                            "text": """Please provide a detailed description of this image. Include:
1. Main subjects and their actions
2. Setting and environment
3. Notable details, colors, and mood
4. Any text visible in the image

Write this as a natural, flowing description that would be useful for searching."""
                        }
                    ],
                }
            ],
        )

        # Extract text from response
        description = message.content[0].text if message.content else "No description generated"

        return AnalysisResponse(
            description=description,
            model_used=request.model,
            tokens_used=message.usage.input_tokens + message.usage.output_tokens if hasattr(message, 'usage') else None
        )

    except anthropic.APIError as e:
        raise HTTPException(status_code=500, detail=f"Claude API error: {str(e)}")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Analysis failed: {str(e)}")


@app.post("/analyze/upload")
async def analyze_uploaded_image(
    file: UploadFile = File(...),
    model: str = "claude-3-5-sonnet-20241022",
    max_tokens: int = 500
):
    """Analyze an uploaded image file"""
    if client is None:
        raise HTTPException(
            status_code=503,
            detail="API key not configured. Call /configure first."
        )

    try:
        # Read and encode image
        image_data = await file.read()
        image_base64 = base64.b64encode(image_data).decode('utf-8')

        # Reuse the analysis logic
        request = AnalysisRequest(
            image_base64=image_base64,
            model=model,
            max_tokens=max_tokens
        )
        return await analyze_image(request)

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Upload failed: {str(e)}")


if __name__ == "__main__":
    print("🚀 Starting Memoria Analysis Service...")
    print("📍 Service will be available at http://localhost:8000")
    print("📖 API docs at http://localhost:8000/docs")

    # Get API key from environment if available
    api_key = os.getenv("ANTHROPIC_API_KEY")
    if api_key:
        client = anthropic.Anthropic(api_key=api_key)
        print("✅ API key loaded from environment")
    else:
        print("⚠️  No API key found. Use /configure endpoint or set ANTHROPIC_API_KEY")

    uvicorn.run(app, host="0.0.0.0", port=8000)
