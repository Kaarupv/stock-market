# Stock trading app

A real-time stock market simulation app built as part of the Flutter course.
This app uses a mock stock data server and simulates trading.

## Demo
Here is a video demo of the application that shows all of the features
https://drive.google.com/file/d/1lKrG4rUFQUQ3Y-_YFbFbLNQVdOcIxC-X/view?usp=sharing

## How to run the backend server:

1. Follow the guide [here](https://github.com/01-edu/public/tree/master/subjects/mobile-dev/stock-market/resources/mock-stock-data-server) and clone the server repo
2. Start the server with `make run` (make sure Docker is running)

This starts the mock stock API at:
`http://<your-local-ip>:5001
`

---

## How to run the flutter app

1. Edit `main.dart` and change the ip to your desired ip

```const baseUrl = 'http://<your-ip>:5001';```

2. Download the dependencies

```flutter pub get```

3. Start the emulator or connect your phyical device and run the application

```flutter run```

## Info

### Monitored stocks

- The selected stock tickers are hardcoded in `main.dart` in the `watched` list.
- There are **20 tickers** being monitored, and they are all served by the provided mock stock API (`/stocks_list` endpoint).
- Company logos are loaded using the Clearbit Logo API:

  `https://logo.clearbit.com/<company-domain>`

### State management (Provider)

- For this project I chose **Provider** as the state management pattern.
- I use **`MarketProvider`** to:
    - keep the list of watched symbols
    - fetch current prices from the mock API 5 times per second

- I use **`PortfolioProvider`** to:
    - load and save the user’s portfolio (cash + holdings)
    - handle all user-specific operations like buying and selling stocks

- I chose Provider because `ChangeNotifier` in my opinion works very well for real-time updates and also I was familiar with using it