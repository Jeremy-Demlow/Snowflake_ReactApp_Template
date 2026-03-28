import { useEffect, useState } from 'react'
import { fetchInventory, type InventoryItem } from '../api'

export default function Inventory() {
  const [items, setItems] = useState<InventoryItem[]>([])
  const [loading, setLoading] = useState(true)
  const [categoryFilter, setCategoryFilter] = useState('')
  const [alertsOnly, setAlertsOnly] = useState(false)

  useEffect(() => {
    const params: Record<string, string> = {}
    if (categoryFilter) params.category = categoryFilter
    if (alertsOnly) params.below_reorder = 'true'
    setLoading(true)
    fetchInventory(params).then(setItems).finally(() => setLoading(false))
  }, [categoryFilter, alertsOnly])

  return (
    <div className="space-y-4">
      <div className="flex gap-3 items-center">
        <select
          value={categoryFilter}
          onChange={(e) => setCategoryFilter(e.target.value)}
          className="border border-gray-300 rounded-md px-3 py-1.5 text-sm bg-white"
        >
          <option value="">All Categories</option>
          {['PARTS', 'EQUIPMENT', 'CONSUMABLES', 'TOOLS'].map(c => (
            <option key={c} value={c}>{c}</option>
          ))}
        </select>
        <label className="flex items-center gap-2 text-sm text-gray-600">
          <input
            type="checkbox"
            checked={alertsOnly}
            onChange={(e) => setAlertsOnly(e.target.checked)}
            className="rounded"
          />
          Low stock only
        </label>
        <span className="text-sm text-gray-500">{items.length} items</span>
      </div>

      <div className="bg-white rounded-lg border border-gray-200 overflow-hidden">
        {loading ? (
          <div className="p-8 text-center text-gray-500">Loading inventory...</div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="bg-gray-50 text-left text-xs font-medium text-gray-500 uppercase">
                  <th className="px-4 py-3">SKU</th>
                  <th className="px-4 py-3">Name</th>
                  <th className="px-4 py-3">Category</th>
                  <th className="px-4 py-3 text-right">Unit Cost</th>
                  <th className="px-4 py-3 text-right">On Hand</th>
                  <th className="px-4 py-3 text-right">Reorder Pt</th>
                  <th className="px-4 py-3">Location</th>
                  <th className="px-4 py-3">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-100">
                {items.map((item) => (
                  <tr key={item.ID} className={`hover:bg-gray-50 ${item.BELOW_REORDER ? 'bg-red-50' : ''}`}>
                    <td className="px-4 py-2.5 text-gray-500 font-mono text-xs">{item.SKU}</td>
                    <td className="px-4 py-2.5 font-medium text-gray-900">{item.NAME}</td>
                    <td className="px-4 py-2.5">
                      <span className="px-2 py-0.5 rounded text-xs font-medium bg-gray-100 text-gray-700">{item.CATEGORY}</span>
                    </td>
                    <td className="px-4 py-2.5 text-right">${item.UNIT_COST?.toFixed(2)}</td>
                    <td className={`px-4 py-2.5 text-right font-medium ${item.BELOW_REORDER ? 'text-red-600' : 'text-gray-900'}`}>
                      {item.QTY_ON_HAND}
                    </td>
                    <td className="px-4 py-2.5 text-right text-gray-500">{item.REORDER_POINT}</td>
                    <td className="px-4 py-2.5 text-gray-600">{item.LOCATION}</td>
                    <td className="px-4 py-2.5">
                      {item.BELOW_REORDER ? (
                        <span className="px-2 py-0.5 rounded text-xs font-medium bg-red-100 text-red-800">LOW STOCK</span>
                      ) : (
                        <span className="px-2 py-0.5 rounded text-xs font-medium bg-green-100 text-green-800">OK</span>
                      )}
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
