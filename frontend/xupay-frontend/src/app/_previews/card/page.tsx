import React from 'react'
import Container from '@/components/ui/Container'
import { Card, CardHeader, CardContent, CardTitle } from '@/components/ui/card'

export default function CardPreview() {
  return (
    <div className="min-h-screen bg-white text-gray-900 py-12">
      <Container>
        <h1 className="text-3xl font-bold mb-6">Card Preview</h1>
        <div className="grid grid-cols-3 gap-6">
          <Card className="p-6">
            <CardHeader>
              <CardTitle>Default Card</CardTitle>
            </CardHeader>
            <CardContent>
              A simple example card used in the preview page.
            </CardContent>
          </Card>

          <Card variant="glass" className="p-6">
            <CardHeader>
              <CardTitle>Glass Card</CardTitle>
            </CardHeader>
            <CardContent>
              A glass variant demonstrates alternative styles.
            </CardContent>
          </Card>

          <Card className="p-6">
            <CardHeader>
              <CardTitle>Action Card</CardTitle>
            </CardHeader>
            <CardContent>
              <div className="text-sm text-gray-500">Contains actions and content.</div>
            </CardContent>
          </Card>
        </div>
      </Container>
    </div>
  )
}
