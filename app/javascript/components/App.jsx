import React from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider, useAuth } from './AuthContext';
import Login from './Login';
import Signup from './Signup';
import Dashboard from './Dashboard';
import UserManagement from './UserManagement';
import AuditLogs from './AuditLogs';
import ForgotPassword from './ForgotPassword';
import ResetPassword from './ResetPassword';
import InquiryForm from './InquiryForm';
import Issues from './Issues';
import Profile from './Profile';
import VerifyEmail from './VerifyEmail';
import ProtectedRoute from './ProtectedRoute';

function LandingPage() {
  const { isAuthenticated } = useAuth();

  // Single div wrapper to avoid DOM node swapping
  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 flex items-center justify-center p-4">
      {isAuthenticated ? (
        <Navigate to="/dashboard" replace />
      ) : (
        <div className="bg-white rounded-lg shadow-xl p-8 max-w-2xl w-full text-center">
          <h1 className="text-5xl font-bold text-gray-800 mb-4">Welcome to Rails 8 + React</h1>
          <p className="text-xl text-gray-600 mb-8">
            Full-stack authentication with esbuild & Tailwind CSS
          </p>

          <div className="flex gap-4 justify-center mb-8">
            <a
              href="/login"
              className="px-8 py-3 bg-indigo-600 text-white rounded-lg hover:bg-indigo-700 transition-colors font-medium text-lg"
            >
              Login
            </a>
            <a
              href="/signup"
              className="px-8 py-3 bg-purple-600 text-white rounded-lg hover:bg-purple-700 transition-colors font-medium text-lg"
            >
              Sign Up
            </a>
          </div>

          <div className="mb-8">
            <a href="/inquiry" className="text-indigo-600 hover:text-indigo-800 font-medium">
              Contact Us / Report an Issue →
            </a>
          </div>

          <div className="grid grid-cols-2 gap-4 text-sm text-gray-500 max-w-md mx-auto">
            <div className="text-left">
              <p>✅ Rails 8.1</p>
              <p>✅ React 19</p>
              <p>✅ esbuild</p>
            </div>
            <div className="text-left">
              <p>✅ Tailwind CSS 4</p>
              <p>✅ Authentication</p>
              <p>✅ PostgreSQL</p>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

function App() {
  return (
    <Router>
      <AuthProvider>
        <Routes>
          <Route path="/" element={<LandingPage />} />
          <Route path="/login" element={<Login />} />
          <Route path="/signup" element={<Signup />} />
          <Route path="/forgot-password" element={<ForgotPassword />} />
          <Route path="/reset-password" element={<ResetPassword />} />
          <Route path="/inquiry" element={<InquiryForm />} />
          <Route
            path="/dashboard"
            element={
              <ProtectedRoute>
                <Dashboard />
              </ProtectedRoute>
            }
          />
          <Route
            path="/users"
            element={
              <ProtectedRoute>
                <UserManagement />
              </ProtectedRoute>
            }
          />
          <Route
            path="/audit-logs"
            element={
              <ProtectedRoute>
                <AuditLogs />
              </ProtectedRoute>
            }
          />
          <Route
            path="/issues"
            element={
              <ProtectedRoute>
                <Issues />
              </ProtectedRoute>
            }
          />
          <Route
            path="/profile"
            element={
              <ProtectedRoute>
                <Profile />
              </ProtectedRoute>
            }
          />
          <Route path="/verify-email" element={<VerifyEmail />} />
        </Routes>
      </AuthProvider>
    </Router>
  );
}

export default App;
