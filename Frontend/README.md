# Frontend - Text to SQL Chatbot UI

React.js chatbot interface for the Text to SQL application.

## Features

- 🤖 Clean chatbot interface
- 💬 Real-time query and results display
- 📊 Beautiful table formatting for SQL results
- 🎨 Blue (#33619f) and white color scheme
- 📱 Fully responsive design

## Setup

1. **Install dependencies:**
   ```bash
   npm install
   ```

2. **Start development server:**
   ```bash
   npm start
   ```

The app will run on http://localhost:3000 (or 3001 if 3000 is busy)

## Build for Production

```bash
npm run build
```

This creates an optimized production build in the `build/` folder.

## Project Structure

```
src/
├── App.js          # Main component with chatbot logic
├── App.css         # All styling
├── index.js        # React entry point
└── index.css       # Global styles

public/
└── index.html      # HTML template
```

## Configuration

The frontend connects to the backend API through the proxy configured in `package.json`:
```json
"proxy": "http://localhost:5000"
```

If your backend runs on a different port, update this value.
