import sys
import os

def scaffold_tool(tool_name):
    # Very simple string replacement for demo purposes.
    # In a real app, use Jinja2.
    template_path = os.path.join(os.path.dirname(__file__), "../resources/ToolTemplate.py.hbs")
    
    with open(template_path, 'r') as f:
        content = f.read()
    
    output_content = content.replace("{{ToolName}}", tool_name).replace("{{ToolName|lower}}", tool_name.lower())
    
    output_file = f"{tool_name}Tool.py"
    if os.path.exists(output_file):
        print(f"Error: {output_file} already exists.")
        sys.exit(1)
        
    with open(output_file, 'w') as f:
        f.write(output_content)
        
    print(f"Successfully created {output_file}")

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python scaffold_tool.py <ToolName>")
        sys.exit(1)
        
    scaffold_tool(sys.argv[1])
