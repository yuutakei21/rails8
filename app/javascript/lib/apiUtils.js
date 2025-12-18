// API error handler utility

export class APIError extends Error {
  constructor(message, status, errors = []) {
    super(message);
    this.name = 'APIError';
    this.status = status;
    this.errors = errors;
  }
}

export async function handleAPIResponse(response) {
  const data = await response.json();

  if (!response.ok) {
    const errorMessage = data.error || data.message || 'An error occurred';
    const errors = data.errors || [errorMessage];
    throw new APIError(errorMessage, response.status, errors);
  }

  return data;
}

export function getErrorMessage(error) {
  if (error instanceof APIError) {
    return error.errors.length > 0 ? error.errors : [error.message];
  }

  if (error.message) {
    return [error.message];
  }

  return ['An unexpected error occurred'];
}
