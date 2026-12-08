import { useQuery } from '@tanstack/react-query'

import { api, ApiError } from './api'
import Console from './components/Console'
import Login from './components/Login'

export default function App() {
  const me = useQuery({ queryKey: ['me'], queryFn: api.me, retry: false })
  if (me.isLoading) return <p className="p-xl text-text-muted">Loading the dispatcher console…</p>
  // Session expiry returns the dispatcher to login (UC13 exception); the queue reloads after signing in again.
  if (me.error instanceof ApiError && me.error.status === 401) return <Login />
  if (me.error) return <p className="p-xl text-warning-text">{(me.error as Error).message}</p>
  return <Console staff={me.data!} />
}
