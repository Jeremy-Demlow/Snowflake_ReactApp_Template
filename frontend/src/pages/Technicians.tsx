import { useEffect, useState } from 'react'
import { fetchTechnicians, type Technician } from '../api'

export default function Technicians() {
  const [techs, setTechs] = useState<Technician[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    fetchTechnicians().then(setTechs).finally(() => setLoading(false))
  }, [])

  return (
    <div className="space-y-4">
      <div className="text-sm text-gray-500">{techs.length} technicians</div>

      <div className="bg-white rounded-lg border border-gray-200 overflow-hidden">
        {loading ? (
          <div className="p-8 text-center text-gray-500">Loading technicians...</div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="bg-gray-50 text-left text-xs font-medium text-gray-500 uppercase">
                  <th className="px-4 py-3">Name</th>
                  <th className="px-4 py-3">Specialty</th>
                  <th className="px-4 py-3">Status</th>
                  <th className="px-4 py-3 text-right">Rate/Hr</th>
                  <th className="px-4 py-3 text-right">Jobs</th>
                  <th className="px-4 py-3 text-right">Revenue</th>
                  <th className="px-4 py-3 text-right">Avg Rev/Job</th>
                  <th className="px-4 py-3 text-right">Callback %</th>
                  <th className="px-4 py-3 text-right">Hours</th>
                  <th className="px-4 py-3 text-right">OT %</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-100">
                {techs.map((tech) => (
                  <tr key={tech.TECH_ID} className="hover:bg-gray-50">
                    <td className="px-4 py-2.5 font-medium text-gray-900">{tech.TECH_NAME}</td>
                    <td className="px-4 py-2.5">
                      <span className={`px-2 py-0.5 rounded text-xs font-medium ${
                        tech.SPECIALTY === 'HVAC' ? 'bg-red-100 text-red-800' :
                        tech.SPECIALTY === 'PLUMBING' ? 'bg-blue-100 text-blue-800' :
                        tech.SPECIALTY === 'ELECTRICAL' ? 'bg-yellow-100 text-yellow-800' :
                        'bg-gray-100 text-gray-700'
                      }`}>{tech.SPECIALTY}</span>
                    </td>
                    <td className="px-4 py-2.5">
                      <span className={`inline-block w-2 h-2 rounded-full mr-1.5 ${
                        tech.TECH_STATUS === 'ACTIVE' ? 'bg-green-500' : 'bg-yellow-500'
                      }`} />
                      <span className="text-xs text-gray-600">{tech.TECH_STATUS}</span>
                    </td>
                    <td className="px-4 py-2.5 text-right">${tech.HOURLY_RATE}</td>
                    <td className="px-4 py-2.5 text-right">{tech.TOTAL_JOBS?.toLocaleString()}</td>
                    <td className="px-4 py-2.5 text-right font-medium">${tech.TOTAL_REVENUE?.toLocaleString()}</td>
                    <td className="px-4 py-2.5 text-right">${tech.AVG_REVENUE_PER_JOB?.toLocaleString()}</td>
                    <td className={`px-4 py-2.5 text-right ${tech.CALLBACK_RATE_PCT > 5 ? 'text-red-600 font-semibold' : 'text-gray-600'}`}>
                      {tech.CALLBACK_RATE_PCT}%
                    </td>
                    <td className="px-4 py-2.5 text-right">{tech.TOTAL_TIMESHEET_HOURS?.toLocaleString()}</td>
                    <td className={`px-4 py-2.5 text-right ${tech.OVERTIME_PCT > 15 ? 'text-orange-600 font-semibold' : 'text-gray-600'}`}>
                      {tech.OVERTIME_PCT}%
                    </td>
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
