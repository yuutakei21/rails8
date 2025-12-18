// Utility functions for making authenticated API requests with CSRF protection

/**
 * Get CSRF token from meta tags
 */
export const getCSRFToken = () => {
  const metaTag = document.querySelector('meta[name="csrf-token"]');
  return metaTag ? metaTag.getAttribute('content') : null;
};

/**
 * Get default headers including CSRF token
 */
export const getHeaders = (contentType = 'application/json') => {
  const headers = {
    'Content-Type': contentType,
  };

  const csrfToken = getCSRFToken();
  if (csrfToken) {
    headers['X-CSRF-Token'] = csrfToken;
  }

  return headers;
};

/**
 * Make a fetch request with CSRF token automatically included
 */
export const fetchWithCSRF = async (url, options = {}) => {
  const defaultOptions = {
    credentials: 'include',
    headers: getHeaders(options.contentType || 'application/json'),
  };

  const mergedOptions = {
    ...defaultOptions,
    ...options,
    headers: {
      ...defaultOptions.headers,
      ...options.headers,
    },
  };

  return fetch(url, mergedOptions);
};

/**
 * APIError class for handling API errors
 */
export class APIError extends Error {
  constructor(message, status, errors = []) {
    super(message);
    this.name = 'APIError';
    this.status = status;
    this.errors = errors;
  }
}

/**
 * Handle API response and throw error if not ok
 */
export const handleAPIResponse = async (response) => {
  if (!response.ok) {
    const data = await response.json().catch(() => ({}));
    const message = data.error || data.message || 'An error occurred';
    const errors = data.errors || [];
    throw new APIError(message, response.status, errors);
  }
  return response.json();
};

/**
 * Get user-friendly error message from error object
 */
export const getErrorMessage = (error) => {
  if (error instanceof APIError) {
    if (error.errors && error.errors.length > 0) {
      return error.errors.join(', ');
    }
    return error.message;
  }
  return error.message || 'An unexpected error occurred';
};
