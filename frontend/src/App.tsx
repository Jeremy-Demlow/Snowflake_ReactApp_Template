import { Routes, Route, NavLink, useLocation } from 'react-router-dom'
import { useState } from 'react'
import Dashboard from './pages/Dashboard'
import Jobs from './pages/Jobs'
import Projects from './pages/Projects'
import Inventory from './pages/Inventory'
import Technicians from './pages/Technicians'
import Schedule from './pages/Schedule'
import AIChat from './pages/AIChat'

const NAV_ITEMS = [
  { path: '/', label: 'Dashboard', icon: '□' },
  { path: '/jobs', label: 'Jobs', icon: '⚡' },
  { path: '/projects', label: 'Projects', icon: '📋' },
  { path: '/inventory', label: 'Inventory', icon: '📦' },
  { path: '/schedule', label: 'Schedule', icon: '📅' },
  { path: '/technicians', label: 'Technicians', icon: '👷' },
  { path: '/ai-chat', label: 'AI Chat', icon: '🤖' },
]

function App() {
  const [sidebarOpen, setSidebarOpen] = useState(true)
  const location = useLocation()

  return (
    <div className="flex h-screen bg-gray-50">
      {/* Sidebar */}
      <aside className={`${sidebarOpen ? 'w-56' : 'w-16'} bg-gray-900 text-white flex flex-col transition-all duration-200`}>
        <div className="p-4 border-b border-gray-700 flex items-center justify-between">
          {sidebarOpen && <h1 className="text-lg font-bold">Atlas</h1>}
          <button
            onClick={() => setSidebarOpen(!sidebarOpen)}
            className="text-gray-400 hover:text-white text-sm"
          >
            {sidebarOpen ? '◀' : '▶'}
          </button>
        </div>
        <nav className="flex-1 py-4">
          {NAV_ITEMS.map((item) => (
            <NavLink
              key={item.path}
              to={item.path}
              end={item.path === '/'}
              className={({ isActive }) =>
                `flex items-center gap-3 px-4 py-2.5 text-sm transition-colors ${
                  isActive
                    ? 'bg-blue-600 text-white'
                    : 'text-gray-300 hover:bg-gray-800 hover:text-white'
                }`
              }
            >
              <span className="text-base">{item.icon}</span>
              {sidebarOpen && <span>{item.label}</span>}
            </NavLink>
          ))}
        </nav>
        <div className="p-4 border-t border-gray-700 text-xs text-gray-500">
          {sidebarOpen && <span>Powered by Snowflake Cortex</span>}
        </div>
      </aside>

      {/* Main content */}
      <div className="flex-1 flex flex-col overflow-hidden">
        {/* Header */}
        <header className="bg-white border-b border-gray-200 px-6 py-3 flex items-center justify-between">
          <h2 className="text-lg font-semibold text-gray-800">
            {NAV_ITEMS.find(n => n.path === location.pathname)?.label || 'Atlas Field Service'}
          </h2>
          <div className="flex items-center gap-3">
            <div className="w-2 h-2 rounded-full bg-green-500" />
            <span className="text-sm text-gray-500">Connected</span>
          </div>
        </header>

        {/* Page content */}
        <main className="flex-1 overflow-y-auto p-6">
          <Routes>
            <Route path="/" element={<Dashboard />} />
            <Route path="/jobs" element={<Jobs />} />
            <Route path="/projects" element={<Projects />} />
            <Route path="/inventory" element={<Inventory />} />
            <Route path="/schedule" element={<Schedule />} />
            <Route path="/technicians" element={<Technicians />} />
            <Route path="/ai-chat" element={<AIChat />} />
          </Routes>
        </main>
      </div>
    </div>
  )
}

export default App
