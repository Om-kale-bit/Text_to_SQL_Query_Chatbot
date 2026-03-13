import React, { useState, useRef, useEffect, useMemo } from 'react';
import axios from 'axios';
import './App.css';
import {
  Chart as ChartJS,
  CategoryScale,
  LinearScale,
  BarElement,
  LineElement,
  ArcElement,
  PointElement,
  Title,
  Tooltip,
  Legend
} from 'chart.js';
import { Bar, Pie, Line, Doughnut } from 'react-chartjs-2';

ChartJS.register(
  CategoryScale,
  LinearScale,
  BarElement,
  LineElement,
  ArcElement,
  PointElement,
  Title,
  Tooltip,
  Legend
);

const MAX_CHATS = 50; // Limit stored chats to prevent localStorage bloat

function App() {
  const [chats, setChats] = useState(() => {
    try {
      const savedChats = localStorage.getItem('sqlChats');
      if (savedChats) {
        const parsed = JSON.parse(savedChats);
        // Lazy timestamp conversion - only convert when needed during render
        return parsed.map(chat => ({
          ...chat,
          messages: chat.messages
        }));
      }
    } catch (error) {
      console.error('Error loading chats from localStorage:', error);
      localStorage.removeItem('sqlChats');
    }
    return [{
      id: Date.now(),
      title: 'New Chat',
      messages: [{
        type: 'bot',
        text: 'Hello! I\'m your SQL Assistant. Ask me anything about your database, and I\'ll generate and execute the SQL query for you.',
        timestamp: new Date()
      }]
    }];
  });
  const [currentChatId, setCurrentChatId] = useState(chats[0].id);
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [inputValue, setInputValue] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const [messageViews, setMessageViews] = useState({}); // Track view mode per message
  const messagesEndRef = useRef(null);
  const saveTimeoutRef = useRef(null);

  const currentChat = useMemo(() => 
    chats.find(chat => chat.id === currentChatId),
    [chats, currentChatId]
  );
  
  const messages = useMemo(() => {
    return currentChat ? currentChat.messages : [];
  }, [currentChat]);

  // Debounced save to localStorage to avoid frequent writes
  useEffect(() => {
    if (saveTimeoutRef.current) {
      clearTimeout(saveTimeoutRef.current);
    }
    saveTimeoutRef.current = setTimeout(() => {
      try {
        // Limit stored chats to prevent localStorage from growing too large
        const chatsToSave = chats.slice(0, MAX_CHATS);
        localStorage.setItem('sqlChats', JSON.stringify(chatsToSave));
      } catch (error) {
        console.error('Error saving chats to localStorage:', error);
        // If localStorage is full, try to save fewer chats
        try {
          const reducedChats = chats.slice(0, 10);
          localStorage.setItem('sqlChats', JSON.stringify(reducedChats));
        } catch (e) {
          console.error('Failed to save even reduced chats:', e);
        }
      }
    }, 500);
    
    return () => {
      if (saveTimeoutRef.current) {
        clearTimeout(saveTimeoutRef.current);
      }
    };
  }, [chats]);

  const scrollToBottom = () => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  };

  useEffect(() => {
    scrollToBottom();
  }, [messages.length]);

  const createNewChat = () => {
    const newChat = {
      id: Date.now(),
      title: 'New Chat',
      messages: [{
        type: 'bot',
        text: 'Hello! I\'m your SQL Assistant. Ask me anything about your database, and I\'ll generate and execute the SQL query for you.',
        timestamp: new Date()
      }]
    };
    setChats(prev => [newChat, ...prev]);
    setCurrentChatId(newChat.id);
    setMessageViews({});
    setSidebarOpen(false);
  };

  const switchChat = (chatId) => {
    setCurrentChatId(chatId);
    setMessageViews({});
    setSidebarOpen(false);
  };

  const deleteChat = (chatId, e) => {
    e.stopPropagation();
    if (chats.length === 1) {
      // If it's the last chat, create a new one
      createNewChat();
    } else if (currentChatId === chatId) {
      // If deleting current chat, switch to another one
      const remainingChats = chats.filter(c => c.id !== chatId);
      setCurrentChatId(remainingChats[0].id);
    }
    setChats(prev => prev.filter(chat => chat.id !== chatId));
  };

  const updateChatTitle = (chatId, firstUserMessage) => {
    setChats(prev => prev.map(chat => 
      chat.id === chatId && chat.title === 'New Chat'
        ? { ...chat, title: firstUserMessage.slice(0, 30) + (firstUserMessage.length > 30 ? '...' : '') }
        : chat
    ));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    
    if (!inputValue.trim() || isLoading) return;

    const userMessage = {
      type: 'user',
      text: inputValue,
      timestamp: new Date()
    };

    // Update chat messages
    setChats(prev => prev.map(chat => 
      chat.id === currentChatId 
        ? { ...chat, messages: [...chat.messages, userMessage] }
        : chat
    ));

    // Update chat title if it's the first user message
    if (currentChat.title === 'New Chat') {
      updateChatTitle(currentChatId, inputValue);
    }

    setInputValue('');
    setIsLoading(true);

    try {
      const response = await axios.post('/api/query', {
        query: inputValue
      });

      console.log('API Response:', response.data);

      const botMessage = {
        type: 'bot',
        timestamp: new Date()
      };

      if (response.data.success) {
        botMessage.text = 'Query executed successfully!';
        botMessage.query = response.data.query;
        botMessage.data = response.data.data;
        botMessage.columns = response.data.columns;
        console.log('Data:', botMessage.data);
        console.log('Columns:', botMessage.columns);
      } else {
        botMessage.text = 'Query execution failed.';
        botMessage.query = response.data.query;
        botMessage.error = response.data.error;
      }

      setChats(prev => prev.map(chat => 
        chat.id === currentChatId 
          ? { ...chat, messages: [...chat.messages, botMessage] }
          : chat
      ));
    } catch (error) {
      const errorMessage = {
        type: 'bot',
        text: 'Sorry, an error occurred: ' + (error.response?.data?.error || error.message),
        timestamp: new Date(),
        isError: true
      };
      setChats(prev => prev.map(chat => 
        chat.id === currentChatId 
          ? { ...chat, messages: [...chat.messages, errorMessage] }
          : chat
      ));
    } finally {
      setIsLoading(false);
    }
  };

  const formatTimestamp = (date) => {
    const dateObj = date instanceof Date ? date : new Date(date);
    return dateObj.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
  };

  const toggleView = (messageIndex, viewMode, chartType = 'bar') => {
    setMessageViews(prev => ({
      ...prev,
      [messageIndex]: { viewMode, chartType }
    }));
  };

  const prepareChartData = useMemo(() => (data, columns, chartType = 'bar') => {
    if (!data || data.length === 0 || !columns || columns.length < 2) return null;

    let labels = [];
    let values = [];
    const isPieOrDoughnut = chartType === 'pie' || chartType === 'doughnut';
    
    // For pie and doughnut charts with many items, limit to top 10 and group rest as "Others"
    if (isPieOrDoughnut && data.length > 10) {
      const processedData = data
        .map(row => ({
          label: String(row[columns[0]]),
          value: typeof row[columns[1]] === 'number' ? row[columns[1]] : parseFloat(row[columns[1]]) || 0
        }))
        .sort((a, b) => b.value - a.value);
      
      const top10 = processedData.slice(0, 10);
      const others = processedData.slice(10);
      
      if (others.length > 0) {
        const othersSum = others.reduce((sum, item) => sum + item.value, 0);
        top10.push({ label: `Others (${others.length} items)`, value: othersSum });
      }
      
      labels = top10.map(item => item.label);
      values = top10.map(item => item.value);
    } else {
      // Use all data for bar/line charts or pie charts with 10 or fewer items
      labels = data.map(row => String(row[columns[0]]));
      values = data.map(row => {
        const val = row[columns[1]];
        return typeof val === 'number' ? val : parseFloat(val) || 0;
      });
    }

    const colors = [
      '#33619f', '#2a4f7f', '#4c8cc2', '#64a5d2', '#7db9dc',
      '#96c8e6', '#afd7f0', '#c8e6fa', '#1e3a5f', '#5a8fc7',
      '#8bb4d9', '#bcd9eb', '#3d6fa8', '#56a0d3', '#7ebde3'
    ];

    return {
      labels,
      datasets: [{
        label: columns[1],
        data: values,
        backgroundColor: colors.slice(0, labels.length),
        borderColor: '#ffffff',
        borderWidth: 2,
        hoverBorderColor: '#33619f',
        hoverBorderWidth: 3
      }]
    };
  }, []);

  const getChartOptions = useMemo(() => (chartType) => {
    const isPieOrDoughnut = chartType === 'pie' || chartType === 'doughnut';
    
    const options = {
      responsive: true,
      maintainAspectRatio: false,
      plugins: {
        legend: {
          display: true,
          position: isPieOrDoughnut ? 'right' : 'top',
          align: 'start',
          labels: {
            font: { size: 10 },
            padding: 6,
            usePointStyle: true,
            boxWidth: 8,
            boxHeight: 8
          },
          maxHeight: isPieOrDoughnut ? 400 : undefined,
          maxWidth: isPieOrDoughnut ? 180 : undefined
        },
        title: {
          display: false
        },
        tooltip: {
          backgroundColor: 'rgba(51, 97, 159, 0.9)',
          titleFont: { size: 14, weight: 'bold' },
          bodyFont: { size: 13 },
          padding: 12,
          cornerRadius: 8,
          displayColors: true,
          callbacks: {
            label: function(context) {
              let label = context.label || '';
              if (label) label += ': ';
              
              if (context.parsed !== null) {
                if (isPieOrDoughnut) {
                  const total = context.dataset.data.reduce((acc, val) => acc + val, 0);
                  const percentage = ((context.parsed / total) * 100).toFixed(1);
                  label += context.parsed + ' (' + percentage + '%)';
                } else {
                  label += context.parsed;
                }
              }
              return label;
            }
          }
        }
      }
    };

    if (chartType === 'bar' || chartType === 'line') {
      options.scales = {
        y: {
          beginAtZero: true,
          ticks: { font: { size: 11 } },
          grid: { color: 'rgba(0, 0, 0, 0.05)' }
        },
        x: {
          ticks: { font: { size: 11 }, maxRotation: 45, minRotation: 0 },
          grid: { display: false }
        }
      };
    }

    return options;
  }, []);

  const renderChart = (data, columns, chartType) => {
    const chartData = prepareChartData(data, columns, chartType);
    if (!chartData) return null;

    const options = getChartOptions(chartType);

    switch (chartType) {
      case 'pie':
        return <Pie data={chartData} options={options} />;
      case 'line':
        return <Line data={chartData} options={options} />;
      case 'doughnut':
        return <Doughnut data={chartData} options={options} />;
      case 'bar':
      default:
        return <Bar data={chartData} options={options} />;
    }
  };

  return (
    <div className="App">
      <div className="chat-container">
        {/* Sidebar */}
        <div className={`sidebar ${sidebarOpen ? 'open' : ''}`}>
          <div className="sidebar-header">
            <button className="new-chat-btn" onClick={createNewChat}>
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path d="M12 5v14M5 12h14" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
              </svg>
              New Chat
            </button>
            <button className="close-sidebar-btn" onClick={() => setSidebarOpen(false)}>
              <svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path d="M18 6L6 18M6 6l12 12" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
              </svg>
            </button>
          </div>
          <div className="chat-history">
            {chats.map((chat) => (
              <div
                key={chat.id}
                className={`chat-history-item ${chat.id === currentChatId ? 'active' : ''}`}
                onClick={() => switchChat(chat.id)}
              >
                <div className="chat-history-icon">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                  </svg>
                </div>
                <div className="chat-history-title">{chat.title}</div>
                <button 
                  className="delete-chat-btn"
                  onClick={(e) => deleteChat(chat.id, e)}
                  title="Delete chat"
                >
                  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <path d="M3 6h18M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                  </svg>
                </button>
              </div>
            ))}
          </div>
        </div>

        {/* Overlay */}
        {sidebarOpen && <div className="overlay" onClick={() => setSidebarOpen(false)}></div>}

        {/* Header */}
        <div className="chat-header">
          <div className="header-content">
            <button className="hamburger-btn" onClick={() => setSidebarOpen(true)}>
              <svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path d="M3 12h18M3 6h18M3 18h18" stroke="white" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
              </svg>
            </button>
            <div className="header-icon">
              <svg width="32" height="32" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z" stroke="white" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
              </svg>
            </div>
            <div className="header-text">
              <h1>SQL Assistant</h1>
              <p>Text to SQL Query Generator</p>
            </div>
          </div>
        </div>

        {/* Messages Area */}
        <div className="messages-container">
          {messages.map((message, index) => (
            <div key={index} className={`message ${message.type}`}>
              <div className="message-content">
                <div className="message-text">{message.text}</div>
                
                {message.query && (
                  <div className="query-box">
                    <div className="query-label">Generated SQL Query:</div>
                    <pre className="query-code">{message.query}</pre>
                  </div>
                )}

                {message.error && (
                  <div className="error-box">
                    <div className="error-label">Error:</div>
                    <div className="error-text">{message.error}</div>
                  </div>
                )}

                {message.data !== undefined && (
                  <div className="results-box">
                    <div className="results-header">
                      <div className="results-label">Results ({message.data.length} rows)</div>
                      {message.data.length > 0 && message.columns && message.columns.length >= 2 && (
                        <div className="view-controls">
                          <button 
                            className={`view-btn ${!messageViews[index]?.viewMode || messageViews[index]?.viewMode === 'table' ? 'active' : ''}`}
                            onClick={() => toggleView(index, 'table')}
                          >
                            📊 Table
                          </button>
                          <button 
                            className={`view-btn ${messageViews[index]?.viewMode === 'chart' ? 'active' : ''}`}
                            onClick={() => toggleView(index, 'chart', messageViews[index]?.chartType || 'bar')}
                          >
                            📈 Chart
                          </button>
                          {messageViews[index]?.viewMode === 'chart' && (
                            <select 
                              className="chart-type-select"
                              value={messageViews[index]?.chartType || 'bar'}
                              onChange={(e) => toggleView(index, 'chart', e.target.value)}
                            >
                              <option value="bar">Bar Chart</option>
                              <option value="pie">Pie Chart</option>
                              <option value="line">Line Chart</option>
                              <option value="doughnut">Doughnut Chart</option>
                            </select>
                          )}
                        </div>
                      )}
                    </div>

                    {message.data.length === 0 && (
                      <div className="no-results-text">The query executed successfully but returned no data.</div>
                    )}

                    {message.data.length > 0 && (
                      <>
                        {(!messageViews[index]?.viewMode || messageViews[index]?.viewMode === 'table') && (
                          <div className="table-container">
                            <table className="results-table">
                              <thead>
                                <tr>
                                  {message.columns.map((col, idx) => (
                                    <th key={idx}>{col}</th>
                                  ))}
                                </tr>
                              </thead>
                              <tbody>
                                {message.data.map((row, rowIdx) => (
                                  <tr key={rowIdx}>
                                    {message.columns.map((col, colIdx) => (
                                      <td key={colIdx}>
                                        {row[col] !== null && row[col] !== undefined 
                                          ? String(row[col]) 
                                          : 'NULL'}
                                      </td>
                                    ))}
                                  </tr>
                                ))}
                              </tbody>
                            </table>
                          </div>
                        )}

                        {messageViews[index]?.viewMode === 'chart' && message.columns && message.columns.length >= 2 && (
                          <div className="chart-wrapper">
                            <div className="chart-container">
                              {renderChart(message.data, message.columns, messageViews[index]?.chartType || 'bar')}
                            </div>
                          </div>
                        )}
                      </>
                    )}
                  </div>
                )}

                <div className="message-time">{formatTimestamp(message.timestamp)}</div>
              </div>
            </div>
          ))}

          {isLoading && (
            <div className="message bot">
              <div className="message-content">
                <div className="typing-indicator">
                  <span></span>
                  <span></span>
                  <span></span>
                </div>
              </div>
            </div>
          )}

          <div ref={messagesEndRef} />
        </div>

        {/* Input Area */}
        <div className="input-container">
          <form onSubmit={handleSubmit} className="input-form">
            <input
              type="text"
              value={inputValue}
              onChange={(e) => setInputValue(e.target.value)}
              placeholder="Ask me about your database..."
              className="message-input"
              disabled={isLoading}
            />
            <button 
              type="submit" 
              className="send-button"
              disabled={isLoading || !inputValue.trim()}
            >
              <svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path d="M22 2L11 13M22 2l-7 20-4-9-9-4 20-7z" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
              </svg>
            </button>
          </form>
        </div>
      </div>
    </div>
  );
}

export default App;
