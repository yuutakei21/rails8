import React, { useState, useEffect } from 'react';
import { useSearchParams, useNavigate, Link } from 'react-router-dom';
import { useAuth } from './AuthContext';
import { useToast } from './Toast';
import { fetchWithCSRF, handleAPIResponse, getErrorMessage } from '../lib/api';
import { Card } from './ui/card';
import { Button } from './ui/button';
import { Spinner } from './ui/spinner';

const VerifyEmail = () => {
  const [searchParams] = useSearchParams();
  const navigate = useNavigate();
  const { user, setUser } = useAuth();
  const toast = useToast();

  const [status, setStatus] = useState('verifying'); // verifying, success, error, resending
  const [errorMessage, setErrorMessage] = useState('');

  const token = searchParams.get('token');

  useEffect(() => {
    if (token) {
      verifyToken(token);
    } else if (user && user.email_verified) {
      setStatus('success');
    } else if (!user) {
      navigate('/login');
    } else {
      setStatus('error');
      setErrorMessage('No verification token provided');
    }
  }, [token, user, navigate]);

  const verifyToken = async (verificationToken) => {
    try {
      const response = await fetchWithCSRF(`/api/email-verifications/${verificationToken}`);

      const data = await handleAPIResponse(response);

      // Update user in context
      setUser(data.user);
      setStatus('success');
      toast.success('Email verified successfully!');
    } catch (error) {
      setStatus('error');
      setErrorMessage(getErrorMessage(error));
    }
  };

  const handleResendVerification = async () => {
    setStatus('resending');
    setErrorMessage('');

    try {
      const response = await fetchWithCSRF('/api/email-verifications/resend', {
        method: 'POST',
        body: JSON.stringify({ email: user?.email }),
      });

      await handleAPIResponse(response);

      toast.success('Verification email sent! Please check your inbox.');
      setStatus('error'); // Back to error state but with success message
    } catch (error) {
      setErrorMessage(getErrorMessage(error));
      setStatus('error');
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-50 py-12 px-4 sm:px-6 lg:px-8">
      <div className="max-w-md w-full">
        {/* Error Message */}
        {errorMessage && status === 'error' && (
          <div className="mb-4 bg-red-50 border border-red-200 rounded-lg p-4">
            <p className="text-red-800 text-sm font-medium">{errorMessage}</p>
          </div>
        )}

        <Card>
          {/* Verifying State */}
          {status === 'verifying' && (
            <div className="text-center">
              <div className="mx-auto w-16 h-16 bg-blue-100 rounded-full flex items-center justify-center mb-4">
                <svg
                  className="w-8 h-8 text-blue-600 animate-spin"
                  fill="none"
                  stroke="currentColor"
                  viewBox="0 0 24 24"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth="2"
                    d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"
                  />
                </svg>
              </div>
              <h2 className="text-2xl font-bold text-gray-900 mb-2">Verifying Email</h2>
              <p className="text-gray-600">Please wait while we verify your email address...</p>
            </div>
          )}

          {/* Success State */}
          {status === 'success' && (
            <div className="text-center">
              <div className="mx-auto w-16 h-16 bg-green-100 rounded-full flex items-center justify-center mb-4">
                <svg
                  className="w-8 h-8 text-green-600"
                  fill="none"
                  stroke="currentColor"
                  viewBox="0 0 24 24"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth="2"
                    d="M5 13l4 4L19 7"
                  />
                </svg>
              </div>
              <h2 className="text-2xl font-bold text-gray-900 mb-2">Email Verified!</h2>
              <p className="text-gray-600 mb-6">
                Your email has been successfully verified. You now have full access to all features.
              </p>
              <div className="flex flex-col gap-3">
                <Button onClick={() => navigate('/dashboard')}>Go to Dashboard</Button>
                <Button variant="outline" onClick={() => navigate('/profile')}>
                  View Profile
                </Button>
              </div>
            </div>
          )}

          {/* Error State */}
          {status === 'error' && (
            <div className="text-center">
              <div className="mx-auto w-16 h-16 bg-red-100 rounded-full flex items-center justify-center mb-4">
                <svg
                  className="w-8 h-8 text-red-600"
                  fill="none"
                  stroke="currentColor"
                  viewBox="0 0 24 24"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth="2"
                    d="M6 18L18 6M6 6l12 12"
                  />
                </svg>
              </div>
              <h2 className="text-2xl font-bold text-gray-900 mb-2">Verification Failed</h2>
              <p className="text-gray-600 mb-6">{errorMessage || 'Unable to verify email'}</p>
              <div className="flex flex-col gap-3">
                {user && !user.email_verified && (
                  <Button onClick={handleResendVerification} disabled={status === 'resending'}>
                    {status === 'resending' && <Spinner className="w-4 h-4 mr-2" />}
                    {status === 'resending' ? 'Sending...' : 'Resend Verification Email'}
                  </Button>
                )}
                <Button variant="outline" onClick={() => navigate('/dashboard')}>
                  Back to Dashboard
                </Button>
              </div>
            </div>
          )}

          {/* Resending State */}
          {status === 'resending' && (
            <div className="text-center">
              <div className="mx-auto w-16 h-16 bg-blue-100 rounded-full flex items-center justify-center mb-4">
                <svg
                  className="w-8 h-8 text-blue-600 animate-spin"
                  fill="none"
                  stroke="currentColor"
                  viewBox="0 0 24 24"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth="2"
                    d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"
                  />
                </svg>
              </div>
              <h2 className="text-2xl font-bold text-gray-900 mb-2">Sending Email</h2>
              <p className="text-gray-600">Please wait...</p>
            </div>
          )}
        </Card>

        {/* Help Text */}
        <div className="mt-6 text-center text-sm text-gray-600">
          <p>
            Need help?{' '}
            <Link to="/inquiry" className="text-blue-600 hover:text-blue-500 font-medium">
              Contact Support
            </Link>
          </p>
        </div>
      </div>
    </div>
  );
};

export default VerifyEmail;
