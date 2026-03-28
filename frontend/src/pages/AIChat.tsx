import { useState, useRef, useEffect } from 'react'
import { streamChat, type ChatMessage } from '../api'

interface DisplayMessage {
  role: 'user' | 'assistant'
  content: string
  loading?: boolean
}

export default function AIChat() {
  const [messages, setMessages] = useState<DisplayMessage[]>([])
  const [input, setInput] = useState('')
  const [streaming, setStreaming] = useState(false)
  const messagesEndRef = useRef<HTMLDivElement>(null)

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' })
  }, [messages])

  async function handleSend() {
    const question = input.trim()
    if (!question || streaming) return

    setInput('')
    const userMsg: DisplayMessage = { role: 'user', content: question }
    setMessages(prev => [...prev, userMsg, { role: 'assistant', content: '', loading: true }])
    setStreaming(true)

    try {
      const chatMessages: ChatMessage[] = [
        ...messages.filter(m => !m.loading).map(m => ({ role: m.role, content: m.content })),
        { role: 'user' as const, content: question },
      ]

      let fullContent = ''
      for await (const chunk of streamChat('FIELD_SERVICE_AGENT', chatMessages)) {
        try {
          const parsed = JSON.parse(chunk)
          // Handle different SSE event structures
          if (parsed.delta?.content) {
            fullContent += parsed.delta.content
          } else if (parsed.content) {
            fullContent += parsed.content
          } else if (parsed.text) {
            fullContent += parsed.text
          } else if (typeof parsed === 'string') {
            fullContent += parsed
          }
        } catch {
          // Non-JSON chunk, append as text
          if (chunk && !chunk.startsWith('{')) {
            fullContent += chunk
          }
        }
        setMessages(prev => {
          const updated = [...prev]
          updated[updated.length - 1] = { role: 'assistant', content: fullContent }
          return updated
        })
      }

      if (!fullContent) {
        setMessages(prev => {
          const updated = [...prev]
          updated[updated.length - 1] = { role: 'assistant', content: 'No response received from the agent.' }
          return updated
        })
      }
    } catch (err) {
      setMessages(prev => {
        const updated = [...prev]
        updated[updated.length - 1] = {
          role: 'assistant',
          content: `Error: ${err instanceof Error ? err.message : 'Failed to get response'}`,
        }
        return updated
      })
    } finally {
      setStreaming(false)
    }
  }

  return (
    <div className="flex flex-col h-[calc(100vh-120px)]">
      {/* Messages */}
      <div className="flex-1 overflow-y-auto space-y-4 pb-4">
        {messages.length === 0 && (
          <div className="text-center py-16">
            <h3 className="text-lg font-semibold text-gray-700 mb-2">Ask Atlas Anything</h3>
            <p className="text-sm text-gray-500 mb-6">Powered by Snowflake Cortex Agent</p>
            <div className="flex flex-wrap gap-2 justify-center max-w-lg mx-auto">
              {[
                'What was our total revenue this month?',
                'Which tech has the highest callback rate?',
                'Show me projects that are over budget',
                'What items are below reorder point?',
                'How does HVAC revenue compare to plumbing?',
              ].map((q) => (
                <button
                  key={q}
                  onClick={() => { setInput(q); }}
                  className="px-3 py-2 text-xs bg-blue-50 text-blue-700 rounded-lg hover:bg-blue-100 border border-blue-200"
                >
                  {q}
                </button>
              ))}
            </div>
          </div>
        )}

        {messages.map((msg, i) => (
          <div key={i} className={`flex ${msg.role === 'user' ? 'justify-end' : 'justify-start'}`}>
            <div className={`max-w-[75%] rounded-lg px-4 py-3 text-sm ${
              msg.role === 'user'
                ? 'bg-blue-600 text-white'
                : 'bg-white border border-gray-200 text-gray-800'
            }`}>
              {msg.loading ? (
                <span className="text-gray-400 animate-pulse">Thinking...</span>
              ) : (
                <div className="whitespace-pre-wrap">{msg.content}</div>
              )}
            </div>
          </div>
        ))}
        <div ref={messagesEndRef} />
      </div>

      {/* Input */}
      <div className="border-t border-gray-200 pt-4">
        <div className="flex gap-3">
          <input
            type="text"
            value={input}
            onChange={(e) => setInput(e.target.value)}
            onKeyDown={(e) => e.key === 'Enter' && handleSend()}
            placeholder="Ask about jobs, revenue, inventory, technicians..."
            className="flex-1 border border-gray-300 rounded-lg px-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
            disabled={streaming}
          />
          <button
            onClick={handleSend}
            disabled={streaming || !input.trim()}
            className="px-6 py-2.5 bg-blue-600 text-white text-sm font-medium rounded-lg hover:bg-blue-700 disabled:opacity-50 disabled:cursor-not-allowed"
          >
            {streaming ? 'Sending...' : 'Send'}
          </button>
        </div>
      </div>
    </div>
  )
}
