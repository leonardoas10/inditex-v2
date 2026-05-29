# Cloud Engineer Practical Test Case

In this test case we will be working under the pretense that you have been hired by a newspaper that wants to set up a website to gain wider audiences. The company is called **NewsNow**.

NewsNow wants to do an MVP of a simple system that will serve news to users. For that, they have distinguished the following technical components:

- **React App** — A static website designed to show the content in an appealing and user friendly way.
- **Node.js REST API** — The backend for the whole system, storing and retrieving data.
- **Admin React App** — Another static React App that will require users to be logged in to add, edit and delete news articles that will be shown via the first App.

Despite its early stage, NewsNow foresees that there will be huge traffic spikes since they will be relying heavily on influencers to create content and advertise it.

Assuming that they want to be as reliant as possible on **PaaS / managed serverless** and that NewsNow has made the corporate decision to work with **AWS**, please answer the following:

## Questions

1. Please create a diagram of the architecture you would propose to them (we recommend using a tool such as draw.io or similar). In addition, please explain the thought process you have followed to reach this decision.

2. Implement a Terraform script set to run these resources on AWS. For the sake of simplicity, you may assume open networks on all ends and just focus on the creation of the infrastructure per se, without having to work on access policies.

3. How would this system be able to handle the massive traffic NewsNow is expecting?

4. What tools would you use to automate the infrastructure deployment?

## Submission

Please submit a solution in a zip file with the Terraform files and the text document/s to answer the questions.

This repository includes the architecture diagram at [assets/architecture.png](../assets/architecture.png) and written answers in [docs/answers.md](answers.md).
