import React, { useState, useEffect } from 'react';

/**
 * MathCaptcha Component
 * Generates simple math problems (addition/subtraction) to prevent spam
 * @param {function} onVerify - Callback function called when answer is verified
 * @param {boolean} isCorrect - State that holds if the answer is correct
 */
export function MathCaptcha({ onVerify }) {
  const [num1, setNum1] = useState(0);
  const [num2, setNum2] = useState(0);
  const [operator, setOperator] = useState('+');
  const [userAnswer, setUserAnswer] = useState('');
  const [isCorrect, setIsCorrect] = useState(false);

  // Generate new math problem
  const generateProblem = () => {
    const n1 = Math.floor(Math.random() * 10) + 1; // 1-10
    const n2 = Math.floor(Math.random() * 10) + 1; // 1-10
    const op = Math.random() > 0.5 ? '+' : '-';

    // Ensure subtraction doesn't result in negative numbers
    if (op === '-' && n1 < n2) {
      setNum1(n2);
      setNum2(n1);
    } else {
      setNum1(n1);
      setNum2(n2);
    }
    setOperator(op);
    setUserAnswer('');
    setIsCorrect(false);
    onVerify(false);
  };

  // Initialize problem on mount
  useEffect(() => {
    generateProblem();
  }, []);

  // Calculate correct answer
  const getCorrectAnswer = () => {
    return operator === '+' ? num1 + num2 : num1 - num2;
  };

  // Verify user's answer
  const handleAnswerChange = (e) => {
    const value = e.target.value;
    setUserAnswer(value);

    const correctAnswer = getCorrectAnswer();
    const correct = parseInt(value, 10) === correctAnswer;
    setIsCorrect(correct);
    onVerify(correct);
  };

  return (
    <div className="space-y-2">
      <label className="block text-sm font-medium text-gray-700">
        Security Check (solve to continue)
      </label>
      <div className="flex items-center gap-3">
        <div className="flex items-center gap-2 px-4 py-2 bg-gray-50 rounded-md border border-gray-300">
          <span className="text-lg font-semibold">{num1}</span>
          <span className="text-lg font-semibold">{operator}</span>
          <span className="text-lg font-semibold">{num2}</span>
          <span className="text-lg font-semibold">=</span>
        </div>
        <input
          type="number"
          value={userAnswer}
          onChange={handleAnswerChange}
          placeholder="?"
          className="w-20 px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
        />
        <button
          type="button"
          onClick={generateProblem}
          className="px-3 py-2 text-sm text-gray-600 hover:text-gray-800 border border-gray-300 rounded-md hover:bg-gray-50"
        >
          New Problem
        </button>
        {isCorrect && <span className="text-green-600 font-medium">✓ Correct</span>}
        {userAnswer && !isCorrect && <span className="text-red-600 font-medium">✗ Try again</span>}
      </div>
    </div>
  );
}

export default MathCaptcha;
