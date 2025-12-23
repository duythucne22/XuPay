import React from 'react'
import Container from '@/components/ui/Container'
import { NeoCard } from '@/components/ui/NeoCard'

export default function NeoPreview() {
  return (
    <div className="min-h-screen bg-white text-gray-900 py-12">
      <Container>
        <h1 className="text-3xl font-bold mb-6">NeoCard Preview</h1>
        <div className="grid grid-cols-2 gap-6">
          <NeoCard className="p-6">
            <h3 className="font-semibold text-white mb-2">NeoCard primary</h3>
            <p className="text-sm text-gray-300">Used for highlighted content and widgets.</p>
          </NeoCard>

          <NeoCard className="p-6 bg-gradient-to-br from-indigo-600 to-violet-700">
            <h3 className="font-semibold text-white mb-2">NeoCard gradient</h3>
            <p className="text-sm text-gray-200">Example gradient variant for visual emphasis.</p>
          </NeoCard>
        </div>
      </Container>
    </div>
  )
}
