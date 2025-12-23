import type { Meta, StoryObj } from '@storybook/react'
import { RecentTransactions } from './RecentTransactions'

const meta: Meta<typeof RecentTransactions> = {
  title: 'Dashboard/RecentTransactions',
  component: RecentTransactions,
}

export default meta
type Story = StoryObj<typeof RecentTransactions>

const sample = [
  { id: '1', type: 'received', from: 'John Doe', amount: 250.0, date: 'Dec 20, 2025', status: 'successful' },
  { id: '2', type: 'sent', to: 'Acme Corp', amount: 120.5, date: 'Dec 18, 2025', status: 'pending' },
  { id: '3', type: 'received', from: 'Jane Smith', amount: 75.25, date: 'Dec 17, 2025', status: 'successful' },
]

export const Default: Story = {
  args: {
    transactions: sample,
    limit: 5,
  },
}
