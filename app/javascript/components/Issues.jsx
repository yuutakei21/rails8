import React, { useState, useEffect } from 'react';
import { useAuth } from './AuthContext';
import { useNavigate } from 'react-router-dom';
import { Button } from './ui/button';
import { Card, CardContent, CardHeader, CardTitle } from './ui/card';
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from './ui/table';
import { SkeletonTable } from './ui/skeleton';

function Issues() {
  const [inquiries, setInquiries] = useState([]);
  const [loading, setLoading] = useState(true);
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [expandedId, setExpandedId] = useState(null);
  const { logout } = useAuth();
  const navigate = useNavigate();

  const fetchInquiries = async () => {
    try {
      setLoading(true);
      const response = await fetch(`/api/inquiries?page=${page}&per_page=20`, {
        credentials: 'include',
      });

      if (response.status === 403 || response.status === 401) {
        navigate('/dashboard');
        return;
      }

      if (response.ok) {
        const data = await response.json();
        setInquiries(data.inquiries);
        setTotalPages(data.pagination.total_pages);
      }
    } catch (error) {
      console.error('Failed to fetch inquiries:', error);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchInquiries();
  }, [page]);

  const handleDelete = async (id, email) => {
    if (!confirm(`Are you sure you want to delete the inquiry from ${email}?`)) {
      return;
    }

    try {
      const response = await fetch(`/api/inquiries/${id}`, {
        method: 'DELETE',
        credentials: 'include',
      });

      if (response.ok) {
        fetchInquiries();
      }
    } catch (error) {
      console.error('Failed to delete inquiry:', error);
    }
  };

  const handleLogout = async () => {
    await logout();
    navigate('/login');
  };

  const toggleExpand = (id) => {
    setExpandedId(expandedId === id ? null : id);
  };

  if (loading) {
    return (
      <div className="min-h-screen bg-gray-50 py-8">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <Card>
            <CardHeader>
              <CardTitle>Issues & Inquiries</CardTitle>
            </CardHeader>
            <CardContent>
              <SkeletonTable rows={10} columns={5} />
            </CardContent>
          </Card>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gray-50">
      <nav className="bg-white shadow-sm mb-6">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex justify-between h-16">
            <div className="flex items-center">
              <h1 className="text-xl font-bold text-gray-800">Inquiry Management</h1>
            </div>
            <div className="flex items-center gap-4">
              <Button variant="outline" onClick={() => navigate('/users')}>
                User Management
              </Button>
              <Button variant="outline" onClick={() => navigate('/audit-logs')}>
                Audit Logs
              </Button>
              <Button variant="outline" onClick={() => navigate('/dashboard')}>
                Dashboard
              </Button>
              <Button variant="ghost" onClick={() => navigate('/profile')}>
                Profile
              </Button>
              <Button variant="outline" onClick={handleLogout}>
                Logout
              </Button>
            </div>
          </div>
        </div>
      </nav>

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center justify-between">
              <span>Customer Inquiries</span>
              <span className="text-sm font-normal text-gray-500">
                Total:{' '}
                {inquiries.length > 0
                  ? `${(page - 1) * 20 + 1}-${(page - 1) * 20 + inquiries.length}`
                  : '0'}
              </span>
            </CardTitle>
          </CardHeader>
          <CardContent>
            {inquiries.length === 0 ? (
              <div className="text-center py-12 text-gray-500">No inquiries found.</div>
            ) : (
              <>
                <Table>
                  <TableHeader>
                    <TableRow>
                      <TableHead>Email</TableHead>
                      <TableHead>Message Preview</TableHead>
                      <TableHead>Date</TableHead>
                      <TableHead className="text-right">Actions</TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {inquiries.map((inquiry) => (
                      <React.Fragment key={inquiry.id}>
                        <TableRow>
                          <TableCell className="font-medium">{inquiry.email}</TableCell>
                          <TableCell>
                            <div className="max-w-md">
                              {expandedId === inquiry.id ? (
                                <div className="whitespace-pre-wrap text-sm">{inquiry.content}</div>
                              ) : (
                                <div className="truncate text-sm text-gray-600">
                                  {inquiry.content.substring(0, 100)}
                                  {inquiry.content.length > 100 && '...'}
                                </div>
                              )}
                              <button
                                onClick={() => toggleExpand(inquiry.id)}
                                className="text-xs text-indigo-600 hover:text-indigo-800 mt-1"
                              >
                                {expandedId === inquiry.id ? 'Show less' : 'Show more'}
                              </button>
                            </div>
                          </TableCell>
                          <TableCell className="text-sm text-gray-500">
                            {inquiry.created_at}
                          </TableCell>
                          <TableCell className="text-right">
                            <Button
                              variant="destructive"
                              size="sm"
                              onClick={() => handleDelete(inquiry.id, inquiry.email)}
                            >
                              Delete
                            </Button>
                          </TableCell>
                        </TableRow>
                      </React.Fragment>
                    ))}
                  </TableBody>
                </Table>

                {totalPages > 1 && (
                  <div className="flex justify-center gap-2 mt-6">
                    <Button
                      variant="outline"
                      onClick={() => setPage((p) => Math.max(1, p - 1))}
                      disabled={page === 1}
                    >
                      Previous
                    </Button>
                    <span className="flex items-center px-4 text-sm text-gray-600">
                      Page {page} of {totalPages}
                    </span>
                    <Button
                      variant="outline"
                      onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
                      disabled={page === totalPages}
                    >
                      Next
                    </Button>
                  </div>
                )}
              </>
            )}
          </CardContent>
        </Card>
      </div>
    </div>
  );
}

export default Issues;
