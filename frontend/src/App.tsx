import { useEffect, useState } from 'react'
import { fetchData, fetchHealth, type SampleRecord, type HealthResponse } from './api'

function App() {
  const [data, setData] = useState<SampleRecord[]>([])
  const [health, setHealth] = useState<HealthResponse | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    async function load() {
      try {
        const [healthRes, dataRes] = await Promise.all([
          fetchHealth(),
          fetchData(),
        ])
        setHealth(healthRes)
        setData(dataRes)
      } catch (err) {
        setError(err instanceof Error ? err.message : 'Failed to load data')
      } finally {
        setLoading(false)
      }
    }
    load()
  }, [])

  if (loading) {
    return (
      <div className="min-h-screen bg-gray-50 flex items-center justify-center">
        <p className="text-gray-500 text-lg">Loading...</p>
      </div>
    )
  }

  if (error) {
    return (
      <div className="min-h-screen bg-gray-50 flex items-center justify-center">
        <div className="bg-red-50 border border-red-200 rounded-lg p-6 max-w-md">
          <h2 className="text-red-800 font-semibold mb-2">Error</h2>
          <p className="text-red-600">{error}</p>
        </div>
      </div>
    )
  }

  return (
    <div className="min-h-screen bg-gray-50">
      <header className="bg-white border-b border-gray-200 px-6 py-4">
        <div className="max-w-6xl mx-auto flex items-center justify-between">
          <h1 className="text-xl font-semibold text-gray-900">
            Snowflake React App Template
          </h1>
          {health && (
            <div className="flex items-center gap-2 text-sm">
              <span className={`inline-block w-2 h-2 rounded-full ${health.snowflake_connected ? 'bg-green-500' : 'bg-red-500'}`} />
              <span className="text-gray-500">
                {health.environment} | Snowflake {health.snowflake_connected ? 'connected' : 'disconnected'}
              </span>
            </div>
          )}
        </div>
      </header>

      <main className="max-w-6xl mx-auto px-6 py-8">
        <div className="bg-white rounded-lg border border-gray-200 overflow-hidden">
          <div className="px-6 py-4 border-b border-gray-200">
            <h2 className="text-lg font-medium text-gray-900">Sample Data</h2>
            <p className="text-sm text-gray-500 mt-1">
              Queried from REACT_APP_DB.PUBLIC.SAMPLE_DATA ({data.length} rows)
            </p>
          </div>
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead>
                <tr className="bg-gray-50 text-left text-sm font-medium text-gray-500">
                  <th className="px-6 py-3">ID</th>
                  <th className="px-6 py-3">Name</th>
                  <th className="px-6 py-3">Category</th>
                  <th className="px-6 py-3 text-right">Value</th>
                  <th className="px-6 py-3">Created</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-200">
                {data.map((row) => (
                  <tr key={row.ID} className="hover:bg-gray-50">
                    <td className="px-6 py-3 text-sm text-gray-500">{row.ID}</td>
                    <td className="px-6 py-3 text-sm font-medium text-gray-900">{row.NAME}</td>
                    <td className="px-6 py-3 text-sm text-gray-500">
                      <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
                        {row.CATEGORY}
                      </span>
                    </td>
                    <td className="px-6 py-3 text-sm text-gray-900 text-right">
                      ${row.VALUE.toFixed(2)}
                    </td>
                    <td className="px-6 py-3 text-sm text-gray-500">
                      {new Date(row.CREATED_AT).toLocaleDateString()}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </main>
    </div>
  )
}

export default App
