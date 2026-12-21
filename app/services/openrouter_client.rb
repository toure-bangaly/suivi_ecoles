require "net/http"
require "json"
require "base64"

class OpenrouterClient
  def initialize
    @api_key = Rails.application.credentials.dig(:openrouter, :api_key)
  end

  def chat(prompt)
    uri = URI("https://openrouter.ai/api/v1/chat/completions")
    request = Net::HTTP::Post.new(uri)
    request["Authorization"] = "Bearer #{@api_key}"
    request["Content-Type"] = "application/json"
    request.body = {
      model: "deepseek/deepseek-chat",
      messages: [{ role: "user", content: prompt }]
    }.to_json

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    body = JSON.parse(response.body)
    body.dig("choices", 0, "message", "content") || "Erreur API (#{response.code}): #{body.dig("error", "message")}"
  rescue StandardError => e
    "Erreur: #{e.message}"
  end
  def transcrire(audio, format)
    uri = URI("https://openrouter.ai/api/v1/audio/transcriptions")
    request = Net::HTTP::Post.new(uri)
    request["Authorization"] = "Bearer #{@api_key}"
    request["Content-Type"] = "application/json"
    request.body = {
      model: "openai/whisper-large-v3",
      input_audio: { data: Base64.strict_encode64(audio), format: format },
      language: "fr"
    }.to_json

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) { |http| http.request(request) }
    body = JSON.parse(response.body)
    body["text"] || "Erreur API (#{response.code}): #{body.dig("error", "message")}"
  rescue StandardError => e
    "Erreur: #{e.message}"
  end
end