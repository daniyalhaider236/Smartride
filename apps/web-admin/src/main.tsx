import { QueryCache, QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'

import { ApiError } from './api'
import App from './App'
import './styles.css'

// Any 401 (session expired or signed out elsewhere) sends the console back to login (UC13 exception).
const queryClient: QueryClient = new QueryClient({
  queryCache: new QueryCache({
    onError: (e, query) => {
      // Not for the sign-in check itself: its 401 simply means "show the login page".
      if (query.queryKey[0] !== 'me' && e instanceof ApiError && e.status === 401) {
        queryClient.resetQueries({ queryKey: ['me'] })
      }
    },
  }),
  defaultOptions: { queries: { retry: (n, e) => !(e instanceof ApiError && e.status < 500) && n < 1, refetchOnWindowFocus: true } },
})

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <QueryClientProvider client={queryClient}>
      <App />
    </QueryClientProvider>
  </StrictMode>,
)
