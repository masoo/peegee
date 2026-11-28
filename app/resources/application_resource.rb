# frozen_string_literal: true

class ApplicationResource < MCP::Resource
  class << self
    # Each resource implements `.content` returning a String.
    def contents(server_context: nil)
      MCP::Resource::TextContents.new(text: content, uri: uri, mime_type: mime_type)
    end
  end
end
