from adk.core import BaseTool
import json
import requests

class WeatherTool(BaseTool):
    def get_schema(self):
        return {
            "name": "get_weather",
            "description": "Get current weather for a city",
            "parameters": {
                "type": "object",
                "properties": {
                    "city": {"type": "string", "description": "City name"}
                },
                "required": ["city"]
            }
        }

    def execute(self, arguments):
        args = json.loads(arguments)
        city = args.get("city")
        # Pseudo-code for api call
        # response = requests.get(f"https://api.weather.com?q={city}")
        return f"Weather in {city} is Sunny, 25C"
