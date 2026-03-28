import { useEffect, useState } from 'react'
import { fetchProjects, type Project } from '../api'

export default function Projects() {
  const [projects, setProjects] = useState<Project[]>([])
  const [loading, setLoading] = useState(true)
  const [statusFilter, setStatusFilter] = useState('')

  useEffect(() => {
    const params: Record<string, string> = {}
    if (statusFilter) params.status = statusFilter
    setLoading(true)
    fetchProjects(params).then(setProjects).finally(() => setLoading(false))
  }, [statusFilter])

  return (
    <div className="space-y-4">
      <div className="flex gap-3 items-center">
        <select
          value={statusFilter}
          onChange={(e) => setStatusFilter(e.target.value)}
          className="border border-gray-300 rounded-md px-3 py-1.5 text-sm bg-white"
        >
          <option value="">All Statuses</option>
          {['PLANNING', 'ACTIVE', 'COMPLETED', 'ON_HOLD', 'CANCELLED'].map(s => (
            <option key={s} value={s}>{s}</option>
          ))}
        </select>
        <span className="text-sm text-gray-500">{projects.length} projects</span>
      </div>

      <div className="bg-white rounded-lg border border-gray-200 overflow-hidden">
        {loading ? (
          <div className="p-8 text-center text-gray-500">Loading projects...</div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="bg-gray-50 text-left text-xs font-medium text-gray-500 uppercase">
                  <th className="px-4 py-3">Project</th>
                  <th className="px-4 py-3">Customer</th>
                  <th className="px-4 py-3">Status</th>
                  <th className="px-4 py-3 text-right">Budget</th>
                  <th className="px-4 py-3 text-right">Actual</th>
                  <th className="px-4 py-3 text-right">Remaining</th>
                  <th className="px-4 py-3 text-right">Margin</th>
                  <th className="px-4 py-3">Dates</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-100">
                {projects.map((p) => (
                  <tr key={p.ID} className="hover:bg-gray-50">
                    <td className="px-4 py-2.5 font-medium text-gray-900 max-w-[200px] truncate">{p.NAME}</td>
                    <td className="px-4 py-2.5 text-gray-600 max-w-[150px] truncate">{p.CUSTOMER_NAME}</td>
                    <td className="px-4 py-2.5">
                      <span className={`px-2 py-0.5 rounded text-xs font-medium ${
                        p.STATUS === 'ACTIVE' ? 'bg-blue-100 text-blue-800' :
                        p.STATUS === 'COMPLETED' ? 'bg-green-100 text-green-800' :
                        p.STATUS === 'ON_HOLD' ? 'bg-yellow-100 text-yellow-800' :
                        'bg-gray-100 text-gray-600'
                      }`}>{p.STATUS}</span>
                    </td>
                    <td className="px-4 py-2.5 text-right">${p.BUDGET?.toLocaleString()}</td>
                    <td className="px-4 py-2.5 text-right">${p.ACTUAL_COST?.toLocaleString()}</td>
                    <td className={`px-4 py-2.5 text-right font-medium ${(p.BUDGET_REMAINING || 0) >= 0 ? 'text-green-600' : 'text-red-600'}`}>
                      ${p.BUDGET_REMAINING?.toLocaleString()}
                    </td>
                    <td className={`px-4 py-2.5 text-right font-medium ${(p.MARGIN_PCT || 0) >= 10 ? 'text-green-600' : (p.MARGIN_PCT || 0) >= 0 ? 'text-yellow-600' : 'text-red-600'}`}>
                      {p.MARGIN_PCT}%
                    </td>
                    <td className="px-4 py-2.5 text-gray-500 text-xs">{p.START_DATE} - {p.END_DATE}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  )
}
