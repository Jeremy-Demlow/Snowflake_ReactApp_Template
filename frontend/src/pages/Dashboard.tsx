import { useEffect, useState } from 'react'
import { fetchKPIs, fetchRevenueTrend, fetchJobsByStatus } from '../api'

function formatCurrency(val: number) {
  return new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD', maximumFractionDigits: 0 }).format(val)
}

export default function Dashboard() {
  const [kpis, setKpis] = useState<any>(null)
  const [jobsByStatus, setJobsByStatus] = useState<any[]>([])
  const [trend, setTrend] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    Promise.all([fetchKPIs(), fetchJobsByStatus(), fetchRevenueTrend(30)])
      .then(([k, j, t]) => {
        setKpis(k[0] || null)
        setJobsByStatus(j)
        setTrend(t)
      })
      .finally(() => setLoading(false))
  }, [])

  if (loading) return <div className="text-gray-500">Loading dashboard...</div>

  return (
    <div className="space-y-6">
      {/* KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <KPICard label="Total Revenue" value={formatCurrency(kpis?.TOTAL_REVENUE || 0)} color="blue" />
        <KPICard label="Active Jobs" value={String(kpis?.ACTIVE_JOBS || 0)} color="green" />
        <KPICard label="Avg Margin" value={`${kpis?.AVG_MARGIN_PCT || 0}%`} color="purple" />
        <KPICard label="Open Invoices" value={formatCurrency(kpis?.OPEN_INVOICES || 0)} color="orange" />
      </div>

      {/* Charts section */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Jobs by Status */}
        <div className="bg-white rounded-lg border border-gray-200 p-6">
          <h3 className="text-sm font-semibold text-gray-700 mb-4">Jobs by Status</h3>
          <div className="space-y-3">
            {jobsByStatus.map((row) => (
              <div key={row.STATUS} className="flex items-center gap-3">
                <span className="text-xs font-medium text-gray-600 w-28">{row.STATUS}</span>
                <div className="flex-1 bg-gray-100 rounded-full h-5">
                  <div
                    className={`h-5 rounded-full ${statusColor(row.STATUS)}`}
                    style={{ width: `${Math.min((row.CNT / (jobsByStatus[0]?.CNT || 1)) * 100, 100)}%` }}
                  />
                </div>
                <span className="text-xs font-bold text-gray-800 w-12 text-right">{row.CNT.toLocaleString()}</span>
              </div>
            ))}
          </div>
        </div>

        {/* Revenue Trend Table */}
        <div className="bg-white rounded-lg border border-gray-200 p-6">
          <h3 className="text-sm font-semibold text-gray-700 mb-4">Revenue Trend (Last 30 Days)</h3>
          <div className="max-h-64 overflow-y-auto">
            <table className="w-full text-xs">
              <thead>
                <tr className="text-gray-500 border-b">
                  <th className="text-left py-2">Date</th>
                  <th className="text-right py-2">Revenue</th>
                  <th className="text-right py-2">Jobs</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-100">
                {trend.slice(-15).map((row: any) => (
                  <tr key={row.DATE}>
                    <td className="py-1.5 text-gray-700">{row.DATE}</td>
                    <td className="py-1.5 text-right text-gray-900 font-medium">{formatCurrency(row.REVENUE)}</td>
                    <td className="py-1.5 text-right text-gray-600">{row.JOB_COUNT}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  )
}

function KPICard({ label, value, color }: { label: string; value: string; color: string }) {
  const colors: Record<string, string> = {
    blue: 'bg-blue-50 border-blue-200 text-blue-700',
    green: 'bg-green-50 border-green-200 text-green-700',
    purple: 'bg-purple-50 border-purple-200 text-purple-700',
    orange: 'bg-orange-50 border-orange-200 text-orange-700',
  }
  return (
    <div className={`rounded-lg border p-5 ${colors[color] || colors.blue}`}>
      <p className="text-xs font-medium opacity-75">{label}</p>
      <p className="text-2xl font-bold mt-1">{value}</p>
    </div>
  )
}

function statusColor(status: string): string {
  const map: Record<string, string> = {
    COMPLETED: 'bg-green-500',
    IN_PROGRESS: 'bg-blue-500',
    SCHEDULED: 'bg-yellow-500',
    CANCELLED: 'bg-gray-400',
    CALLBACK: 'bg-red-500',
  }
  return map[status] || 'bg-gray-400'
}
