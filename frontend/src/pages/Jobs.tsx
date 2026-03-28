import { useEffect, useState } from 'react'
import { fetchJobs, type Job } from '../api'

export default function Jobs() {
  const [jobs, setJobs] = useState<Job[]>([])
  const [loading, setLoading] = useState(true)
  const [statusFilter, setStatusFilter] = useState('')
  const [typeFilter, setTypeFilter] = useState('')

  useEffect(() => {
    const params: Record<string, string> = {}
    if (statusFilter) params.status = statusFilter
    if (typeFilter) params.job_type = typeFilter
    setLoading(true)
    fetchJobs(params).then(setJobs).finally(() => setLoading(false))
  }, [statusFilter, typeFilter])

  return (
    <div className="space-y-4">
      {/* Filters */}
      <div className="flex gap-3 items-center">
        <select
          value={statusFilter}
          onChange={(e) => setStatusFilter(e.target.value)}
          className="border border-gray-300 rounded-md px-3 py-1.5 text-sm bg-white"
        >
          <option value="">All Statuses</option>
          {['SCHEDULED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED', 'CALLBACK'].map(s => (
            <option key={s} value={s}>{s}</option>
          ))}
        </select>
        <select
          value={typeFilter}
          onChange={(e) => setTypeFilter(e.target.value)}
          className="border border-gray-300 rounded-md px-3 py-1.5 text-sm bg-white"
        >
          <option value="">All Types</option>
          {['INSTALL', 'REPAIR', 'MAINTENANCE', 'INSPECTION', 'WARRANTY'].map(t => (
            <option key={t} value={t}>{t}</option>
          ))}
        </select>
        <span className="text-sm text-gray-500">{jobs.length} jobs</span>
      </div>

      {/* Table */}
      <div className="bg-white rounded-lg border border-gray-200 overflow-hidden">
        {loading ? (
          <div className="p-8 text-center text-gray-500">Loading jobs...</div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="bg-gray-50 text-left text-xs font-medium text-gray-500 uppercase">
                  <th className="px-4 py-3">ID</th>
                  <th className="px-4 py-3">Type</th>
                  <th className="px-4 py-3">Status</th>
                  <th className="px-4 py-3">Priority</th>
                  <th className="px-4 py-3">Customer</th>
                  <th className="px-4 py-3">Technician</th>
                  <th className="px-4 py-3">Date</th>
                  <th className="px-4 py-3 text-right">Revenue</th>
                  <th className="px-4 py-3 text-right">Margin</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-100">
                {jobs.map((job) => {
                  const totalCost = job.LABOR_COST + job.MATERIAL_COST
                  const margin = job.REVENUE > 0 ? ((job.REVENUE - totalCost) / job.REVENUE * 100) : 0
                  return (
                    <tr key={job.ID} className="hover:bg-gray-50">
                      <td className="px-4 py-2.5 text-gray-500">#{job.ID}</td>
                      <td className="px-4 py-2.5">
                        <span className="px-2 py-0.5 rounded text-xs font-medium bg-blue-100 text-blue-800">{job.JOB_TYPE}</span>
                      </td>
                      <td className="px-4 py-2.5">
                        <StatusBadge status={job.STATUS} />
                      </td>
                      <td className="px-4 py-2.5">
                        <PriorityBadge priority={job.PRIORITY} />
                      </td>
                      <td className="px-4 py-2.5 text-gray-700 max-w-[150px] truncate">{job.CUSTOMER_NAME}</td>
                      <td className="px-4 py-2.5 text-gray-700">{job.TECH_NAME}</td>
                      <td className="px-4 py-2.5 text-gray-500">{job.SCHEDULED_DATE}</td>
                      <td className="px-4 py-2.5 text-right font-medium">${job.REVENUE.toLocaleString()}</td>
                      <td className={`px-4 py-2.5 text-right font-medium ${margin >= 20 ? 'text-green-600' : margin >= 0 ? 'text-yellow-600' : 'text-red-600'}`}>
                        {margin.toFixed(1)}%
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  )
}

function StatusBadge({ status }: { status: string }) {
  const colors: Record<string, string> = {
    COMPLETED: 'bg-green-100 text-green-800',
    IN_PROGRESS: 'bg-blue-100 text-blue-800',
    SCHEDULED: 'bg-yellow-100 text-yellow-800',
    CANCELLED: 'bg-gray-100 text-gray-600',
    CALLBACK: 'bg-red-100 text-red-800',
  }
  return <span className={`px-2 py-0.5 rounded text-xs font-medium ${colors[status] || 'bg-gray-100 text-gray-600'}`}>{status}</span>
}

function PriorityBadge({ priority }: { priority: string }) {
  const colors: Record<string, string> = {
    EMERGENCY: 'text-red-600 font-bold',
    HIGH: 'text-orange-600 font-semibold',
    NORMAL: 'text-gray-600',
    LOW: 'text-gray-400',
  }
  return <span className={`text-xs ${colors[priority] || 'text-gray-500'}`}>{priority}</span>
}
