"use client"

import { RecentTransactions } from '@/components/dashboard/RecentTransactions'

export default function RecentTransactionsPreview() {
  const sample = [
    { id: '1', type: 'received', from: 'John Doe', amount: 250.0, date: 'Dec 20, 2025', status: 'successful' },
    { id: '2', type: 'sent', to: 'Acme Corp', amount: 120.5, date: 'Dec 18, 2025', status: 'pending' },
    { id: '3', type: 'received', from: 'Jane Smith', amount: 75.25, date: 'Dec 17, 2025', status: 'successful' },
    { id: '4', type: 'sent', to: 'Vendor', amount: 40.0, date: 'Dec 15, 2025', status: 'failed' },
  ]

  return (
    <div style={{ minHeight: '100vh' }}>
      <div style={{ paddingTop: 56 }}>
        <div className="container mx-auto px-6 py-8">
          <h2 className="text-2xl font-bold mb-4">Recent Transactions Preview</h2>
          <RecentTransactions transactions={sample} limit={5} />
        </div>
      </div>
    </div>
  )
}
