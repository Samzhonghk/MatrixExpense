const express = require('express');
const cors = require('cors');
// TODO: Replace with your actual Stripe Secret Key (sk_test_...)
// You can find this in your Stripe Dashboard -> Developers -> API keys
const stripe = require('stripe')('sk_test_YOUR_SECRET_KEY_HERE');

const app = express();
app.use(cors());
app.use(express.json());

app.post('/payment-sheet', async (req, res) => {
  try {
    // 1. Create a Customer (Optional, but good practice)
    // In a real app, you would save this customer ID to your database
    const customer = await stripe.customers.create();

    // 2. Create an Ephemeral Key (Required for the Payment Sheet)
    const ephemeralKey = await stripe.ephemeralKeys.create(
      {customer: customer.id},
      {apiVersion: '2023-10-16'}
    );

    // 3. Create a PaymentIntent
    const paymentIntent = await stripe.paymentIntents.create({
      amount: 19900, // ¥199.00
      currency: 'cny',
      customer: customer.id,
      automatic_payment_methods: {
        enabled: true,
      },
    });

    // 4. Return the secrets to the client
    res.json({
      paymentIntent: paymentIntent.client_secret,
      ephemeralKey: ephemeralKey.secret,
      customer: customer.id,
      publishableKey: 'pk_test_51Sdn5qJBh7faycYhNa4hYWNJIkPiFtQFsEusplrEOOzJbulW6wZTjQ7mQ0Bk7BYFW83qikTSsulMW6SRO77HGA5U00zC7Wmn27'
    });
  } catch (e) {
    console.error(e);
    res.status(400).json({ error: e.message });
  }
});

const PORT = 3000;
app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
  console.log('Make sure to replace "sk_test_YOUR_SECRET_KEY_HERE" with your actual Stripe Secret Key!');
});
