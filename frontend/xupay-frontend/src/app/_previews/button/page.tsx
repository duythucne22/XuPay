import React from 'react'
import Container from '@/components/ui/Container'
import { Button } from '@/components/ui/button'

export default function ButtonPreview() {
  return (
    <div className="min-h-screen bg-white text-gray-900 py-12">
      <Container>
        <h1 className="text-3xl font-bold mb-6">Button Preview</h1>
        <div className="flex items-center gap-4">
          <Button>Default</Button>
          <Button variant="outline">Outline</Button>
          <Button variant="ghost">Ghost</Button>
          <Button asChild>
            <a href="#">As Link</a>
          </Button>
        </div>
      </Container>
    </div>
  )
}
