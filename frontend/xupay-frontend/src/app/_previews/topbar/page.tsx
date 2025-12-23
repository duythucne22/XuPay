"use client"

import { Topbar } from '@/components/layout/Topbar'

export default function TopbarPreview() {
  return (
    <div style={{ minHeight: '100vh' }}>
      <Topbar onMenuClick={() => {}} />
      <main style={{ paddingTop: 56, padding: 32 }}>
        <h2 className="text-2xl font-bold mb-4">Topbar Preview</h2>
        <p className="mb-8">This page previews the Topbar component in a simulated app shell.</p>
        <div style={{ height: 800, border: '1px dashed #ddd', borderRadius: 8 }}>
          <p style={{ padding: 24, textAlign: 'center' }}>Scrollable content placeholder</p>
        </div>
      </main>
    </div>
  )
}
