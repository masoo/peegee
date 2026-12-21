# MCP server application tool base class
class ApplicationTool < MCP::Tool
  # Password length accepted from clients. The upper limit keeps a single request from exhausting memory or CPU.
  MIN_LENGTH = 8
  MAX_LENGTH = 128

  class << self
    # Keep the class name as the tool name (e.g. "PasswordGeneratorTool") as it was with fast-mcp,
    # instead of the mcp gem's default snake_case handle.
    def inherited(subclass)
      super
      subclass.tool_name(subclass.name)
    end

    # Each tool implements `#call` returning a Hash; it is returned as JSON text and as structured content.
    # A Hash with `:error` is reported as a tool error.
    def call(server_context: nil, **arguments)
      result = new.call(**arguments)
      MCP::Tool::Response.new(
        [ { type: "text", text: JSON.generate(result) } ],
        structured_content: result,
        error: result.key?(:error)
      )
    end
  end
end
