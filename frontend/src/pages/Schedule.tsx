import { useEffect, useState } from 'react'
import { fetchSchedule } from '../api'

export default function Schedule() {
  const [schedule, setSchedule] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [date, setDate] = useState(() => new Date().toISOString().slice(0, 10))

  useEffect(() => {
    setLoading(true)
    fetchSchedule({ date }).then(setSchedule).finally(() => setLoading(false))
  }, [date])

  // Group by technician
  const byTech: Record<string, any[]> = {}
  schedule.forEach((job) => {
    const key = job.TECH_NAME || 'Unassigned'
    if (!byTech[key]) byTech[key] = []
    byTech[key].push(job)
  })

  return (
    <div className="space-y-4">
      <div className="flex gap-3 items-center">
        <input
          type="date"
          value={date}
          onChange={(e) => setDate(e.target.value)}
          className="border border-gray-300 rounded-md px-3 py-1.5 text-sm bg-white"
        />
        <button
          onClick={() => setDate(new Date().toISOString().slice(0, 10))}
          className="px-3 py-1.5 text-sm bg-blue-600 text-white rounded-md hover:bg-blue-700"
        >
          Today
        </button>
        <span className="text-sm text-gray-500">{schedule.length} jobs scheduled</span>
      </div>

      {loading ? (
        <div className="text-gray-500">Loading schedule...</div>
      ) : schedule.length === 0 ? (
        <div className="bg-white rounded-lg border border-gray-200 p-12 text-center text-gray-500">
          No jobs scheduled for {date}
        </div>
      ) : (
        <div className="space-y-4">
          {Object.entries(byTech).map(([techName, jobs]) => (
            <div key={techName} className="bg-white rounded-lg border border-gray-200">
              <div className="px-4 py-3 bg-gray-50 border-b border-gray-200 flex items-center justify-between">
                <div className="flex items-center gap-2">
                  <span className="inline-block w-2.5 h-2.5 rounded-full bg-green-500" />
                  <span className="font-medium text-gray-900">{techName}</span>
                  <span className="text-xs text-gray-500">({jobs[0]?.TECH_SPECIALTY})</span>
                </div>
                <span className="text-xs text-gray-500">{jobs.length} jobs</span>
              </div>
              <div className="divide-y divide-gray-100">
                {jobs.map((job: any) => (
                  <div key={job.JOB_ID} className="px-4 py-3 flex items-center justify-between">
                    <div>
                      <span className="text-sm font-medium text-gray-900">{job.CUSTOMER_NAME}</span>
                      <span className="text-xs text-gray-500 ml-2">{job.CUSTOMER_ADDRESS}, {job.CUSTOMER_CITY}</span>
                    </div>
                    <div className="flex items-center gap-3">
                      <span className={`px-2 py-0.5 rounded text-xs font-medium ${
                        job.PRIORITY === 'EMERGENCY' ? 'bg-red-100 text-red-800' :
                        job.PRIORITY === 'HIGH' ? 'bg-orange-100 text-orange-800' :
                        'bg-gray-100 text-gray-600'
                      }`}>{job.PRIORITY}</span>
                      <span className="px-2 py-0.5 rounded text-xs font-medium bg-blue-100 text-blue-800">{job.JOB_TYPE}</span>
                      <span className="text-xs text-gray-500">{job.ESTIMATED_HOURS}h est</span>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}
